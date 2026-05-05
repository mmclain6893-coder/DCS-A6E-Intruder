dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."devices.lua")

local LiteningPod  = GetSelf()
local sensor_data  = get_base_data()
local UPDATE_DT    = 0.02
make_default_activity(UPDATE_DT)

-- CLSID assigned to AN/AAQ-28 Litening II pod in custom_weapons.lua
local LITENING_CLSID = "{E1F68D46-62B0-4B61-A801-C9FBD060A9BF}"

local POD_OFF   = 0
local POD_STBY  = 1
local POD_OPER  = 2
local POD_LASER = 3

-- Discrete FOV half-angles for 5 zoom levels (wide → narrow)
local ZOOM_FOVS = {
    math.rad(20.0),   -- Z1 wide   (~FLIR wide)
    math.rad(10.0),   -- Z2 medium (matches internal TRAM default)
    math.rad(5.0),    -- Z3
    math.rad(2.5),    -- Z4
    math.rad(1.2),    -- Z5 narrow (high magnification)
}

local POD_STBY_WARMUP = 90.0  -- seconds; skipped on hot start

local pod_state      = POD_OFF
local pod_present    = false
local pod_zoom       = 2       -- default zoom matches internal TRAM
local pod_stby_timer = 0.0
local pod_laser_timer = 0.0

-- Shared param handles read by dcms_vdi.lua
local ph_active    = get_param_handle("POD_ACTIVE")     -- 1 when OPER or LASER
local ph_state     = get_param_handle("POD_STATE")      -- 0-3
local ph_fov_rad   = get_param_handle("POD_FOV_RAD")    -- current half-FOV
local ph_laser     = get_param_handle("POD_LASER_FIRING")
local ph_zoom_lvl  = get_param_handle("POD_ZOOM_LEVEL") -- 1-5

local ws_dev = nil
local function get_ws()
    if ws_dev then return ws_dev end
    local ok, dev = pcall(GetDevice, devices.WEAPON_SYSTEM)
    if ok and dev then ws_dev = dev end
    return ws_dev
end

local function detect_pod()
    local ws = get_ws()
    if not ws then return false end
    for st = 0, 4 do
        local ok, info = pcall(function() return ws:get_station_info(st) end)
        if ok and info and info.CLSID == LITENING_CLSID then
            return true
        end
    end
    return false
end

LiteningPod:listen_command(Keys.PodPowerCycle)
LiteningPod:listen_command(Keys.PodLaserFire)
LiteningPod:listen_command(Keys.PodLaserOff)
LiteningPod:listen_command(Keys.PodZoomIn)
LiteningPod:listen_command(Keys.PodZoomOut)

function SetCommand(command, value)
    if command == Keys.PodPowerCycle then
        if pod_present then
            if pod_state == POD_OFF then
                pod_state      = POD_STBY
                pod_stby_timer = 0.0
            elseif pod_state == POD_STBY then
                -- skip remaining warmup manually
                pod_state = POD_OPER
            elseif pod_state == POD_OPER or pod_state == POD_LASER then
                pod_state       = POD_OFF
                pod_laser_timer = 0.0
            end
        end
    elseif command == Keys.PodLaserFire then
        if pod_state == POD_OPER then
            pod_state       = POD_LASER
            pod_laser_timer = 0.0
        end
    elseif command == Keys.PodLaserOff then
        if pod_state == POD_LASER then
            pod_state       = POD_OPER
            pod_laser_timer = 0.0
        end
    elseif command == Keys.PodZoomIn then
        if pod_zoom < 5 then pod_zoom = pod_zoom + 1 end
    elseif command == Keys.PodZoomOut then
        if pod_zoom > 1 then pod_zoom = pod_zoom - 1 end
    end
end

function post_initialize()
    pod_present = detect_pod()
    local birth = LockOn_Options.init_conditions.birth_place
    if pod_present and (birth == "GROUND_HOT" or birth == "AIR_HOT") then
        pod_state = POD_OPER
    else
        pod_state = POD_OFF
    end
    ph_active:set(0)
    ph_state:set(pod_state)
    ph_fov_rad:set(ZOOM_FOVS[pod_zoom])
    ph_laser:set(0)
    ph_zoom_lvl:set(pod_zoom)
end

function update()
    pod_present = detect_pod()

    -- Pod removed from station while running
    if not pod_present and pod_state ~= POD_OFF then
        pod_state       = POD_OFF
        pod_stby_timer  = 0.0
        pod_laser_timer = 0.0
    end

    -- STBY warmup auto-advance to OPER
    if pod_state == POD_STBY then
        pod_stby_timer = pod_stby_timer + UPDATE_DT
        if pod_stby_timer >= POD_STBY_WARMUP then
            pod_state = POD_OPER
        end
    end

    -- Laser safety cutoff at 60 s continuous lasing
    if pod_state == POD_LASER then
        pod_laser_timer = pod_laser_timer + UPDATE_DT
        if pod_laser_timer >= 60.0 then
            pod_state       = POD_OPER
            pod_laser_timer = 0.0
        end
    end

    local is_active = pod_present and (pod_state == POD_OPER or pod_state == POD_LASER)
    ph_active:set(is_active and 1 or 0)
    ph_state:set(pod_state)
    ph_fov_rad:set(ZOOM_FOVS[pod_zoom])
    ph_laser:set((pod_state == POD_LASER) and 1 or 0)
    ph_zoom_lvl:set(pod_zoom)
end
