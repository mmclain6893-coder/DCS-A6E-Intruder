dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."Systems/electric_system_api.lua")
dofile(LockOn_Options.script_path.."devices.lua")

local VDIControlSystem 	    = GetSelf()
local sensor_data = get_base_data()
local update_time_step = 0.02
make_default_activity(update_time_step)

local ias_conversion_to_knots = 1.9504132
local ias_conversion_to_kmh = 3.6 
local DEGREE_TO_RAD  = 0.0174532925199433
local RAD_TO_DEGREE  = 57.29577951308233
local METER_TO_INCH = 3.2808

local vdi_base_enable = get_param_handle("VDI_DIS_ENABLE")
local vdi_simbol_enable = get_param_handle("VDI_SIM_DIS_ENABLE")
local vdi_analog_enable = get_param_handle("VDI_ANALOG_DIS_ENABLE")
local vdi_cloud_tex_enable = get_param_handle("VDI_CLOUD_DIS_ENABLE")
local vdi_ground_tex_enable = get_param_handle("VDI_ANALOG_GROUND_ENABLE")
local vdi_ground_moving = get_param_handle("VDI_ANALOG_GROUND_MOVING")
local vdi_bank_angle = get_param_handle("VDI_BANK")
local vdi_ana_roll = get_param_handle("VDI_ANALOG_ADI_ROLL")
local vdi_bank_up = get_param_handle("VDI_BANK_MOVE_PARAM")
local vdi_bg_pitch = get_param_handle("VDI_BG_PITCH")
local vdi_impact_pitch = get_param_handle("VDI_PITCH_MOVE")
local vdi_impact_yaw = get_param_handle("VDI_YAW_MOVE")
local vdi_analog_test = get_param_handle("VDI_ANALOG_TEST_ENABLE")
local vdi_tc_test = get_param_handle("VDI_TC_TEST_ENABLE")
local test_uhf = get_param_handle("UHF_DISPLAY")
local vdi_tram_enable = get_param_handle("VDI_TRAM_ENABLE")
local vdi_tram_cross_x = get_param_handle("VDI_TRAM_CROSS_X")
local vdi_tram_cross_y = get_param_handle("VDI_TRAM_CROSS_Y")
local vdi_tram_rel = get_param_handle("VDI_TRAM_REL")
local vdi_tram_laser = get_param_handle("VDI_TRAM_LASER")
local vdi_tram_mode_text = get_param_handle("VDI_TRAM_MODE_TEXT")
local vdi_tram_status_text = get_param_handle("VDI_TRAM_STATUS_TEXT")
local vdi_tram_rel_cue_y = get_param_handle("VDI_TRAM_REL_CUE_Y")
local vdi_tram_range_text = get_param_handle("VDI_TRAM_RANGE_TEXT")
local vdi_tram_ttr_text = get_param_handle("VDI_TRAM_TTR_TEXT")
local vdi_tram_steer_x = get_param_handle("VDI_TRAM_STEER_X")
local vdi_tram_tgt_sym_x = get_param_handle("VDI_TRAM_TGT_SYM_X")
local vdi_tram_tgt_sym_y = get_param_handle("VDI_TRAM_TGT_SYM_Y")
local vdi_tram_tgt_sym_type = get_param_handle("VDI_TRAM_TGT_SYM_TYPE")
local vdi_tram_dive_text = get_param_handle("VDI_TRAM_DIVE_TEXT")
local vdi_radar_enable = get_param_handle("VDI_RADAR_ENABLE")
local rdr_mode = get_param_handle("A6E_RDR_MODE")
local rdr_range_m = get_param_handle("A6E_RDR_RANGE_M")
local rdr_cursor_az = get_param_handle("A6E_RDR_CURSOR_AZ")
local rdr_cursor_range_m = get_param_handle("A6E_RDR_CURSOR_RANGE_M")
local rdr_gstab = get_param_handle("A6E_RDR_GSTAB")
local rdr_stab_valid = get_param_handle("A6E_RDR_STAB_VALID")
local rdr_designated_param = get_param_handle("A6E_RDR_DESIGNATED")
local rdr_cursor_x = get_param_handle("A6E_RDR_CURSOR_X")
local rdr_cursor_y = get_param_handle("A6E_RDR_CURSOR_Y")
local rdr_target_x = get_param_handle("A6E_RDR_TARGET_X")
local rdr_target_y = get_param_handle("A6E_RDR_TARGET_Y")
local rdr_steer_x = get_param_handle("A6E_RDR_STEER_X")
local rdr_mode_text = get_param_handle("A6E_RDR_MODE_TEXT")
local rdr_status_text = get_param_handle("A6E_RDR_STATUS_TEXT")
local rdr_range_text = get_param_handle("A6E_RDR_RANGE_TEXT")
local rdr_cursor_text = get_param_handle("A6E_RDR_CURSOR_TEXT")
local radar_tdc_azimuth = get_param_handle("RADAR_TDC_AZIMUTH")
local radar_tdc_range = get_param_handle("RADAR_TDC_RANGE")

-- HUD CCRP/TRAM wagon-wheel cue params.
local hud_ccrp_target_valid = get_param_handle("HUD_CCRP_TARGET_VALID")
local hud_ccrp_target_x     = get_param_handle("HUD_CCRP_TARGET_X")
local hud_ccrp_target_y     = get_param_handle("HUD_CCRP_TARGET_Y")
local ptn_master_arm = get_param_handle("PTN_521")
local ptn_release_bomb_salvo = get_param_handle("PTN_536")
local ptn_release_bomb_train = get_param_handle("PTN_537")
local ptn_attack_gcb = get_param_handle("PTN_539")
local ptn_attack_delay = get_param_handle("PTN_540")
local ptn_attack_lab_tgt = get_param_handle("PTN_541")
local ptn_attack_lab_ip = get_param_handle("PTN_542")
local ptn_attack_rocket = get_param_handle("PTN_543")
local ptn_attack_hi_loft = get_param_handle("PTN_544")
local ptn_attack_straight = get_param_handle("PTN_545")
local ptn_attack_general = get_param_handle("PTN_546")

-- TRAM display FOV: +/-10 degrees half-angle (internal sensor fallback)
local TRAM_FOV_HALF_RAD = math.rad(10)

-- Litening pod shared param handles (written by litening_pod.lua)
local ph_pod_active  = get_param_handle("POD_ACTIVE")
local ph_pod_state   = get_param_handle("POD_STATE")
local ph_pod_fov_rad = get_param_handle("POD_FOV_RAD")
local ph_pod_laser   = get_param_handle("POD_LASER_FIRING")
local ph_pod_zoom    = get_param_handle("POD_ZOOM_LEVEL")

local last_pod_fov_rad = TRAM_FOV_HALF_RAD

local tram_designated = 0
local tram_target_range_m = 1800
local weapon_device = nil
local tram_slew_x = 0
local tram_slew_y = 0


local tram_world_x     = 0
local tram_world_z     = 0
local tram_world_alt   = 0
local tram_world_valid = false

local VDI_SENSOR_TRAM = 0
local VDI_SENSOR_RADAR = 1
local vdi_sensor_mode = VDI_SENSOR_TRAM

local NM_TO_M = 1852
local RDR_AZ_LIMIT = math.rad(60)
local rdr_ranges = {5 * NM_TO_M, 10 * NM_TO_M, 20 * NM_TO_M, 40 * NM_TO_M}
local rdr_range_index = 3
local radar_designated = 0
local radar_world_x = 0
local radar_world_z = 0
local radar_world_alt = 0
local radar_world_valid = false

local SWITCH_OFF = 0
local SWITCH_ON = 1
local SWITCH_TEST = -1

switch_count = 0
function _switch_counter()
    switch_count = switch_count + 1
    return switch_count
end

CURRENT_DISPLAY = 1
CURRENT_LIGHTNESS = 1.0

SELF_LOC_X_LAST = 0
SELF_LOC_Y_LAST = 0

local vdi_control_off = _switch_counter()
local vdi_control_stby = _switch_counter()
local vdi_control_tc = _switch_counter()
local vdi_control_tc_C = _switch_counter()
local vdi_control_analog = _switch_counter()
local vdi_control_test = _switch_counter()

target_status = {
    {vdi_control_off , SWITCH_ON, get_param_handle("PTN_135"), "PTN_135"},
    {vdi_control_stby , SWITCH_OFF, get_param_handle("PTN_136"), "PTN_136"},
    {vdi_control_tc , SWITCH_OFF, get_param_handle("PTN_137"), "PTN_137"},
    {vdi_control_tc_C , SWITCH_OFF, get_param_handle("PTN_138"), "PTN_138"},
    {vdi_control_analog , SWITCH_OFF, get_param_handle("PTN_139"), "PTN_139"},
    {vdi_control_test, SWITCH_OFF, get_param_handle("PTN_140"), "PTN_140"},
}

current_status = {
    {vdi_control_off , SWITCH_OFF,},
    {vdi_control_stby , SWITCH_OFF,},
    {vdi_control_tc , SWITCH_OFF,},
    {vdi_control_tc_C , SWITCH_OFF,},
    {vdi_control_analog , SWITCH_OFF,},
    {vdi_control_test, SWITCH_OFF,},
}

function update_switch_status()
    local switch_moving_step = 0.25
    for k,v in pairs(target_status) do
        if math.abs(target_status[k][2] - current_status[k][2]) < switch_moving_step then
            current_status[k][2] = target_status[k][2]
        elseif target_status[k][2] > current_status[k][2] then
            current_status[k][2] = current_status[k][2] + switch_moving_step
        elseif target_status[k][2] < current_status[k][2] then
            current_status[k][2] = current_status[k][2] - switch_moving_step
        end
        target_status[k][3]:set(current_status[k][2])
        local temp_switch_ref = get_clickable_element_reference(target_status[k][4])
        if temp_switch_ref then temp_switch_ref:update() end
    end
end

function init_analog()
    local self_loc_x , own_alt, self_loc_y = sensor_data.getSelfCoordinates()
    SELF_LOC_X_LAST = self_loc_x
    SELF_LOC_Y_LAST = self_loc_y
    for i = 1, 12, 1 do
        temp_control = get_param_handle("VDI_ANALOG_CLOUD_MOVING_"..i)
        if i == 11 or i == 12 then
            temp_control:set(1.1)
        elseif i == 2 then
            temp_control:set(0.65)
        elseif i == 7  then
            temp_control:set(0.7)
        elseif i == 3 then
            temp_control:set(0.3)
        elseif i == 6 then
            temp_control:set(0.2)
        elseif i == 4 then
            temp_control:set(0.4)
        elseif i == 5 then
            temp_control:set(0.825)
        elseif i == 9 then
            temp_control:set(1.25)
        elseif i == 8 then
            temp_control:set(1.5)
        elseif i == 1 then
            temp_control:set(1.55)
        elseif i == 10 then
            temp_control:set(1.675)
        end
    end
end

function post_initialize()
    local birth = LockOn_Options.init_conditions.birth_place
    if birth == "GROUND_HOT" or birth == "AIR_HOT" then
        target_status = {
            {vdi_control_off , SWITCH_OFF, get_param_handle("PTN_135"), "PTN_135"},
            {vdi_control_stby , SWITCH_OFF, get_param_handle("PTN_136"), "PTN_136"},
            {vdi_control_tc , SWITCH_OFF, get_param_handle("PTN_137"), "PTN_137"},
            {vdi_control_tc_C , SWITCH_OFF, get_param_handle("PTN_138"), "PTN_138"},
            {vdi_control_analog , SWITCH_ON, get_param_handle("PTN_139"), "PTN_139"},
            {vdi_control_test, SWITCH_OFF, get_param_handle("PTN_140"), "PTN_140"},
        }
        CURRENT_DISPLAY = vdi_control_analog
        init_analog()
    end

    for k,v in pairs(target_status) do
        current_status[k][2] = target_status[k][2]
        target_status[k][3]:set(current_status[k][2])
    end
    vdi_tram_enable:set(0)
    vdi_tram_cross_x:set(0)
    vdi_tram_cross_y:set(0)
    vdi_tram_rel:set(0)
    vdi_tram_laser:set(0)
    vdi_tram_mode_text:set("TRAM STBY")
    vdi_tram_status_text:set("NO TGT")
    vdi_tram_rel_cue_y:set(0)
    vdi_tram_range_text:set("----")
    vdi_tram_ttr_text:set("----")
    vdi_tram_steer_x:set(0)
    vdi_tram_tgt_sym_x:set(0)
    vdi_tram_tgt_sym_y:set(0)
    vdi_tram_tgt_sym_type:set(0)
    vdi_tram_dive_text:set("")
    vdi_radar_enable:set(0)
    rdr_mode:set(0)
    rdr_range_m:set(rdr_ranges[rdr_range_index])
    rdr_cursor_az:set(0)
    rdr_cursor_range_m:set(rdr_ranges[rdr_range_index] * 0.45)
    rdr_gstab:set(0)
    rdr_stab_valid:set(1)
    rdr_designated_param:set(0)
    rdr_cursor_x:set(0)
    rdr_cursor_y:set(-0.08)
    rdr_target_x:set(0)
    rdr_target_y:set(-0.08)
    rdr_steer_x:set(0)
    rdr_mode_text:set("RDR STBY")
    rdr_status_text:set("NO TGT")
    rdr_range_text:set("RNG 20")
    rdr_cursor_text:set("CUR --")
    hud_ccrp_target_valid:set(0)
    hud_ccrp_target_x:set(0)
    hud_ccrp_target_y:set(0)
    vdi_tc_test:set(0)
    vdi_analog_test:set(0)
end

local function get_weapon_device()
    if weapon_device ~= nil then
        return weapon_device
    end
    local ok, dev = pcall(GetDevice, devices.WEAPON_SYSTEM)
    if ok and dev then
        weapon_device = dev
    end
    return weapon_device
end

local function clamp(value, min_value, max_value)
    if value < min_value then return min_value end
    if value > max_value then return max_value end
    return value
end

local function wrap_pi(angle)
    while angle > math.pi do angle = angle - 2 * math.pi end
    while angle < -math.pi do angle = angle + 2 * math.pi end
    return angle
end

local function is_tc_display()
    return CURRENT_DISPLAY == vdi_control_tc or CURRENT_DISPLAY == vdi_control_tc_C
end

local function is_radar_selected()
    return is_tc_display() and vdi_sensor_mode == VDI_SENSOR_RADAR
end

local function set_radar_range_index(index)
    rdr_range_index = index
    if rdr_range_index < 1 then rdr_range_index = #rdr_ranges end
    if rdr_range_index > #rdr_ranges then rdr_range_index = 1 end

    local selected_range = rdr_ranges[rdr_range_index]
    rdr_range_m:set(selected_range)
    rdr_cursor_range_m:set(clamp(rdr_cursor_range_m:get(), 300, selected_range))
end

local function set_radar_world_from_cursor()
    local wx, walt, wz = sensor_data.getSelfCoordinates()
    local heading = sensor_data.getMagneticHeading()
    local radar_alt = sensor_data.getRadarAltitude()
    local ground_rng = clamp(rdr_cursor_range_m:get(), 300, rdr_range_m:get())
    local az = clamp(rdr_cursor_az:get(), -RDR_AZ_LIMIT, RDR_AZ_LIMIT)

    radar_world_x = wx + ground_rng * math.sin(heading + az)
    radar_world_z = wz + ground_rng * math.cos(heading + az)
    radar_world_alt = walt - radar_alt
    radar_world_valid = true
    radar_designated = 1
end

local function slew_radar_cursor(az_delta, range_delta)
    rdr_cursor_az:set(clamp(rdr_cursor_az:get() + az_delta, -RDR_AZ_LIMIT, RDR_AZ_LIMIT))
    rdr_cursor_range_m:set(clamp(rdr_cursor_range_m:get() + range_delta, 300, rdr_range_m:get()))
    radar_world_valid = false
end

VDIControlSystem:listen_command(Keys.VDIControlOff)
VDIControlSystem:listen_command(Keys.VDIControlSTBY)
VDIControlSystem:listen_command(Keys.VDIControlTC)
VDIControlSystem:listen_command(Keys.VDIControlTCCal)
VDIControlSystem:listen_command(Keys.VDIControlAnalog)
VDIControlSystem:listen_command(Keys.VDIControlTest)
VDIControlSystem:listen_command(Keys.PlaneChgTargetNext)
VDIControlSystem:listen_command(Keys.PlaneChgTargetPrev)
VDIControlSystem:listen_command(Keys.TRAMSlewLeft)
VDIControlSystem:listen_command(Keys.TRAMSlewRight)
VDIControlSystem:listen_command(Keys.TRAMSlewUp)
VDIControlSystem:listen_command(Keys.TRAMSlewDown)
VDIControlSystem:listen_command(Keys.TRAMDesignate)
VDIControlSystem:listen_command(Keys.TRAMUndesignate)
VDIControlSystem:listen_command(Keys.TRAMNoseDesignate)
VDIControlSystem:listen_command(Keys.VDIBrightnessUP)
VDIControlSystem:listen_command(Keys.VDIBrightnessDOWN)
VDIControlSystem:listen_command(Keys.VDISensorCycle)
VDIControlSystem:listen_command(Keys.RadarModeOFF)
VDIControlSystem:listen_command(Keys.RadarModeSTBY)
VDIControlSystem:listen_command(Keys.RadarModeSearch)
VDIControlSystem:listen_command(Keys.RadarModeTC)
VDIControlSystem:listen_command(Keys.RadarModeA2G)
VDIControlSystem:listen_command(Keys.RadarMode)
VDIControlSystem:listen_command(Keys.RadarModeCW)
VDIControlSystem:listen_command(Keys.RadarModeCCW)
VDIControlSystem:listen_command(Keys.RadarRangeLongShort)
VDIControlSystem:listen_command(Keys.RadarRangeCycle)

function SetCommand(command, value)
    if command == Keys.VDIControlOff then
        target_status[CURRENT_DISPLAY][2] = SWITCH_OFF
        target_status[vdi_control_off][2] = SWITCH_ON
        CURRENT_DISPLAY = vdi_control_off
    elseif command == Keys.VDIControlSTBY then
        target_status[CURRENT_DISPLAY][2] = SWITCH_OFF
        target_status[vdi_control_stby][2] = SWITCH_ON
        CURRENT_DISPLAY = vdi_control_stby
    elseif command == Keys.VDIControlTC then
        target_status[CURRENT_DISPLAY][2] = SWITCH_OFF
        target_status[vdi_control_tc][2] = SWITCH_ON
        CURRENT_DISPLAY = vdi_control_tc
    elseif command == Keys.VDIControlTCCal then
        target_status[CURRENT_DISPLAY][2] = SWITCH_OFF
        target_status[vdi_control_tc_C][2] = SWITCH_ON
        CURRENT_DISPLAY = vdi_control_tc_C
    elseif command == Keys.VDIControlAnalog then
        target_status[CURRENT_DISPLAY][2] = SWITCH_OFF
        target_status[vdi_control_analog][2] = SWITCH_ON
        CURRENT_DISPLAY = vdi_control_analog
        init_analog()
    elseif command == Keys.VDIControlTest then
        target_status[vdi_control_test][2] = 1 - target_status[vdi_control_test][2]
    elseif command == Keys.VDISensorCycle then
        if vdi_sensor_mode == VDI_SENSOR_TRAM then
            vdi_sensor_mode = VDI_SENSOR_RADAR
            set_radar_range_index(rdr_range_index)
        else
            vdi_sensor_mode = VDI_SENSOR_TRAM
        end
    elseif command == Keys.RadarModeOFF or command == Keys.RadarModeSTBY then
        vdi_sensor_mode = VDI_SENSOR_TRAM
        radar_designated = 0
        radar_world_valid = false
    elseif command == Keys.RadarModeSearch or command == Keys.RadarModeTC or command == Keys.RadarModeA2G then
        vdi_sensor_mode = VDI_SENSOR_RADAR
        if not is_tc_display() then
            target_status[CURRENT_DISPLAY][2] = SWITCH_OFF
            target_status[vdi_control_tc][2] = SWITCH_ON
            CURRENT_DISPLAY = vdi_control_tc
        end
    elseif command == Keys.RadarMode or command == Keys.RadarModeCW or command == Keys.RadarModeCCW then
        if vdi_sensor_mode == VDI_SENSOR_RADAR then
            vdi_sensor_mode = VDI_SENSOR_TRAM
        else
            vdi_sensor_mode = VDI_SENSOR_RADAR
            if not is_tc_display() then
                target_status[CURRENT_DISPLAY][2] = SWITCH_OFF
                target_status[vdi_control_tc][2] = SWITCH_ON
                CURRENT_DISPLAY = vdi_control_tc
            end
        end
    elseif command == Keys.RadarRangeLongShort then
        if value == 1 then
            set_radar_range_index(#rdr_ranges)
        elseif value == 0 then
            set_radar_range_index(2)
        else
            set_radar_range_index(rdr_range_index + 1)
        end
    elseif command == Keys.RadarRangeCycle then
        set_radar_range_index(rdr_range_index + 1)
    elseif command == Keys.PlaneChgTargetNext then
        if is_radar_selected() then
            set_radar_world_from_cursor()
        else
            tram_designated = 1
            tram_world_valid = false
        end
    elseif command == Keys.PlaneChgTargetPrev then
        if is_radar_selected() then
            radar_designated = 0
            radar_world_valid = false
        else
            tram_designated = 0
            tram_world_valid = false
            tram_slew_x = 0
            tram_slew_y = 0
        end
    elseif command == Keys.TRAMSlewLeft then
        if is_radar_selected() then
            slew_radar_cursor(-math.rad(0.4), 0)
        else
            tram_slew_x = tram_slew_x - 0.015
            tram_world_valid = false
            tram_designated = 1
        end
    elseif command == Keys.TRAMSlewRight then
        if is_radar_selected() then
            slew_radar_cursor(math.rad(0.4), 0)
        else
            tram_slew_x = tram_slew_x + 0.015
            tram_world_valid = false
            tram_designated = 1
        end
    elseif command == Keys.TRAMSlewUp then
        if is_radar_selected() then
            slew_radar_cursor(0, math.max(rdr_range_m:get() * 0.008, 80))
        else
            tram_slew_y = tram_slew_y + 0.015
            tram_world_valid = false
            tram_designated = 1
        end
    elseif command == Keys.TRAMSlewDown then
        if is_radar_selected() then
            slew_radar_cursor(0, -math.max(rdr_range_m:get() * 0.008, 80))
        else
            tram_slew_y = tram_slew_y - 0.015
            tram_world_valid = false
            tram_designated = 1
        end
    elseif command == Keys.TRAMDesignate then
        if is_radar_selected() then
            set_radar_world_from_cursor()
        else
            tram_designated = 1
            tram_world_valid = false
        end
    elseif command == Keys.TRAMUndesignate then
        if is_radar_selected() then
            radar_designated = 0
            radar_world_valid = false
        else
            tram_designated = 0
            tram_world_valid = false
            tram_slew_x = 0
            tram_slew_y = 0
        end
    elseif command == Keys.TRAMNoseDesignate then
        if is_radar_selected() then
            local pitch_rad = sensor_data.getPitch()
            local radar_alt = sensor_data.getRadarAltitude()
            local dep = math.max(-pitch_rad, math.rad(1))
            local slant = math.min(radar_alt / math.sin(dep), rdr_range_m:get())
            rdr_cursor_az:set(0)
            rdr_cursor_range_m:set(clamp(slant * math.cos(dep), 300, rdr_range_m:get()))
            set_radar_world_from_cursor()
        else
        -- Project the aircraft nose vector onto the ground and lock TRAM there.
        -- Workflow: roll in toward the target visually, put the nose on it, press this key.
        local wx, walt, wz = sensor_data.getSelfCoordinates()
        local pitch_rad   = sensor_data.getPitch()
        local heading_rad = sensor_data.getMagneticHeading()
        local radar_alt   = sensor_data.getRadarAltitude()
        local dep = math.max(-pitch_rad, math.rad(1))   -- at least 1 deg depression
        local slant = math.min(radar_alt / math.sin(dep), 20000)
        local ground_rng  = slant * math.cos(dep)
        tram_world_x   = wx    + ground_rng * math.sin(heading_rad)
        tram_world_z   = wz    + ground_rng * math.cos(heading_rad)
        tram_world_alt = walt  - radar_alt
        tram_world_valid = true
        tram_designated  = 1
        tram_slew_x = 0
        tram_slew_y = 0
        end
    elseif command == Keys.VDIBrightnessUP then
        CURRENT_LIGHTNESS = CURRENT_LIGHTNESS + 0.1
        if CURRENT_LIGHTNESS > 1.0 then CURRENT_LIGHTNESS = 1.0 end
    elseif command == Keys.VDIBrightnessDOWN then
        CURRENT_LIGHTNESS = CURRENT_LIGHTNESS - 0.1
        if CURRENT_LIGHTNESS < 0.1 then CURRENT_LIGHTNESS = 0.1 end
    end

    if tram_slew_x > 0.95 then tram_slew_x = 0.95 end
    if tram_slew_x < -0.95 then tram_slew_x = -0.95 end
    if tram_slew_y > 0.95 then tram_slew_y = 0.95 end
    if tram_slew_y < -0.95 then tram_slew_y = -0.95 end
end

function update_AnalogPage(is_display)
    local current_opac = CURRENT_LIGHTNESS * is_display
    vdi_ground_tex_enable:set(current_opac)
    vdi_analog_enable:set(current_opac)
    vdi_cloud_tex_enable:set(current_opac)

    local moving_step = 0.005
    local self_loc_x , own_alt, self_loc_y = sensor_data.getSelfCoordinates()
    if (self_loc_x == SELF_LOC_X_LAST) and (self_loc_y == SELF_LOC_Y_LAST) then
        moving_step = 0
    else
        moving_step = math.sqrt((self_loc_x - SELF_LOC_X_LAST)^2 + (self_loc_y - SELF_LOC_Y_LAST)^2 ) / 5 * 0.005
    end
    SELF_LOC_X_LAST = self_loc_x
    SELF_LOC_Y_LAST = self_loc_y
    local current_move = vdi_ground_moving:get()
    if current_move > - 0.7 then
        vdi_ground_moving:set(current_move - moving_step)
    else
        vdi_ground_moving:set(current_move + 1 - moving_step)
    end
    local temp_control 
    local temp_opac
    for i = 1, 12, 1 do
        temp_control = get_param_handle("VDI_ANALOG_CLOUD_MOVING_"..i)
        temp_opac = get_param_handle("VDI_ANALOG_CLOUD_OPAC_"..i)
        current_move = temp_control:get()
        if current_move > 2 then
            temp_control:set(0.3)
            current_move = 0.3
        else
            temp_control:set(current_move + moving_step)
        end
        if current_move < 0.4 then
            temp_opac:set(((current_move - 0.3) * 4) * current_opac)
        else
            temp_opac:set(1 * current_opac)
        end
    end
    vdi_ana_roll:set(sensor_data.getRoll())
    vdi_bg_pitch:set(- sensor_data.getPitch() * 0.5)
end

function update_base_simble(is_display)
    local current_opac = CURRENT_LIGHTNESS * is_display
    vdi_simbol_enable:set(current_opac * 2)
    vdi_impact_pitch:set(- sensor_data.getAngleOfAttack() * 0.5)
    vdi_impact_yaw:set(- sensor_data.getAngleOfSlide() * 0.5)
    vdi_bank_angle:set(- sensor_data.getRoll() * 0.5)
    vdi_bank_up:set(math.abs(sensor_data.getRoll() * 0.05))
end

function get_attack_mode_name()
    if ptn_attack_gcb:get() > 0.5 then
        return "GCB"
    elseif ptn_attack_delay:get() > 0.5 then
        return "DELAY"
    elseif ptn_attack_lab_tgt:get() > 0.5 then
        return "LAB TGT"
    elseif ptn_attack_lab_ip:get() > 0.5 then
        return "LAB IP"
    elseif ptn_attack_rocket:get() > 0.5 then
        return "ROCKET"
    elseif ptn_attack_hi_loft:get() > 0.5 then
        return "HI LOFT"
    elseif ptn_attack_straight:get() > 0.5 then
        return "STRAIGHT"
    elseif ptn_attack_general:get() > 0.5 then
        return "GENERAL"
    end
    return "MAN"
end

function update_tram_page(is_display)
    local visible = CURRENT_LIGHTNESS * 0.9 * is_display
    vdi_tram_enable:set(visible)
    if visible < 0.01 then
        vdi_tram_rel:set(0)
        vdi_tram_laser:set(0)
        vdi_tram_rel_cue_y:set(0)
        vdi_tram_steer_x:set(0)
        vdi_tram_tgt_sym_type:set(0)
        hud_ccrp_target_valid:set(0)
        hud_ccrp_target_x:set(0)
        hud_ccrp_target_y:set(0)
        return
    end

    local pitch       = sensor_data.getPitch()
    local heading     = sensor_data.getMagneticHeading()
    local radar_alt   = sensor_data.getRadarAltitude()
    local ias         = sensor_data.getIndicatedAirSpeed()
    local aoa         = sensor_data.getAngleOfAttack()
    local aos         = sensor_data.getAngleOfSlide()
    local tas = math.max(ias, 20)

    -- Select FOV: Litening pod when active (wider zoom range), else internal TRAM
    local pod_active   = ph_pod_active:get() > 0.5
    local pod_warming  = (not pod_active) and (ph_pod_state:get() == 1)
    local active_fov   = pod_active and ph_pod_fov_rad:get() or TRAM_FOV_HALF_RAD
    local sensor_label = pod_active and "LTNG" or "TRAM"

    -- Invalidate world lock when pod zoom changes (FOV change shifts angular scale)
    local current_fov = ph_pod_fov_rad:get()
    if pod_active and math.abs(current_fov - last_pod_fov_rad) > 0.001 then
        tram_world_valid  = false
        last_pod_fov_rad  = current_fov
    end

    -- CROSSHAIR: world-coordinate target tracking vs. free-slew
    local cross_x = 0
    local cross_y = 0
    local steer_x = 0

    if tram_designated == 1 then
        if not tram_world_valid then
            local wx, walt, wz = sensor_data.getSelfCoordinates()
            local az  = tram_slew_x * active_fov
            local el  = pitch + tram_slew_y * active_fov
            local dep = math.max(-el, 0.01)
            local slant = math.max(radar_alt / math.sin(dep), 200)
            slant = math.min(slant, 20000)
            local ground_rng = slant * math.cos(dep)
            tram_world_x   = wx + ground_rng * math.sin(heading + az)
            tram_world_z   = wz + ground_rng * math.cos(heading + az)
            tram_world_alt = walt - radar_alt
            tram_world_valid = true
        end

        local wx, walt, wz = sensor_data.getSelfCoordinates()
        local dx = tram_world_x - wx
        local dz = tram_world_z - wz
        local da = tram_world_alt - walt
        local ground_rng = math.sqrt(dx * dx + dz * dz)
        tram_target_range_m = math.sqrt(ground_rng * ground_rng + da * da)
        if tram_target_range_m < 100 then tram_target_range_m = 100 end

        local tgt_bearing = math.atan2(dx, dz)
        local rel_bearing = tgt_bearing - heading
        while rel_bearing >  math.pi do rel_bearing = rel_bearing - 2 * math.pi end
        while rel_bearing < -math.pi do rel_bearing = rel_bearing + 2 * math.pi end

        local tgt_elevation = math.atan2(da, ground_rng)
        local rel_elevation = tgt_elevation - pitch

        cross_x = rel_bearing  / active_fov
        cross_y = rel_elevation / active_fov

        -- Steering cue: bearing error scaled +/-1
        steer_x = rel_bearing / math.rad(25)
    else
        -- Free-slew mode: crosshair stays exactly where user put it
        -- (no AoA/AoS coupling — it should not drift with aircraft motion)
        tram_world_valid = false
        cross_x = tram_slew_x
        cross_y = tram_slew_y

        local dep = math.max(-(pitch + tram_slew_y * active_fov), 0.01)
        local slant = math.min(math.max(radar_alt / math.sin(dep), 200), 20000)
        tram_target_range_m = slant
        steer_x = 0
    end

    if cross_x >  0.95 then cross_x =  0.95 end
    if cross_x < -0.95 then cross_x = -0.95 end
    if cross_y >  0.95 then cross_y =  0.95 end
    if cross_y < -0.95 then cross_y = -0.95 end
    if steer_x >  1.0 then steer_x =  1.0 end
    if steer_x < -1.0 then steer_x = -1.0 end

    vdi_tram_cross_x:set(cross_x)
    vdi_tram_cross_y:set(cross_y)
    vdi_tram_steer_x:set(steer_x)

    -- HUD CCRP/TRAM wagon-wheel feed.
    -- While slewing or designated, the HUD reticle follows the same TRAM crosshair.
    -- Undesignate hides it.
    if tram_designated == 1 then
        hud_ccrp_target_valid:set(1)
        hud_ccrp_target_x:set(cross_x)
        hud_ccrp_target_y:set(cross_y)
    else
        hud_ccrp_target_valid:set(0)
        hud_ccrp_target_x:set(0)
        hud_ccrp_target_y:set(0)
    end

    -- CCRP BOMB COMPUTER
    local g         = 9.81
    local h_agl     = math.max(radar_alt, 10)
    local tas_h     = math.max(tas * math.cos(pitch), 1)

    local dive_rad  = math.max(-pitch, 0)
    local h_eff     = h_agl + tram_target_range_m * math.sin(dive_rad) * 0.4
    local tof       = math.sqrt(2 * math.max(h_eff, 10) / g)
    local rel_range = tas_h * tof * 0.82

    local gnd_range = 0
    if tram_world_valid then
        local wx, walt, wz = sensor_data.getSelfCoordinates()
        local dx = tram_world_x - wx
        local dz = tram_world_z - wz
        gnd_range = math.sqrt(dx * dx + dz * dz)
    else
        gnd_range = tram_target_range_m * math.cos(math.max(dive_rad, 0.01))
    end

    local ttr = 999
    if tas_h > 5 then
        ttr = (gnd_range - rel_range) / tas_h
    end
    ttr = math.max(ttr, -10)
    ttr = math.min(ttr, 999)

    -- Release cue bar
    local cue_y
    if ttr >= 0 then
        local norm = math.min(ttr / 30.0, 1.0)
        cue_y = cross_y + norm * (0.90 - cross_y)
    else
        cue_y = cross_y - 0.06
    end
    if cue_y >  0.92 then cue_y =  0.92 end
    if cue_y < -0.92 then cue_y = -0.92 end
    vdi_tram_rel_cue_y:set(cue_y)

    -- TEXT READOUTS
    local attack_mode_name = get_attack_mode_name()
    vdi_tram_mode_text:set(sensor_label .. " " .. attack_mode_name)
    vdi_tram_range_text:set(string.format("R%04d", math.floor(tram_target_range_m)))
    if ttr >= 0 and ttr < 99 then
        vdi_tram_ttr_text:set(string.format("T%04.1f", ttr))
    elseif ttr < 0 then
        vdi_tram_ttr_text:set("REL--")
    else
        vdi_tram_ttr_text:set("T----")
    end
    -- Dive angle normally; show pod zoom level when Litening is active
    if pod_active then
        vdi_tram_dive_text:set(string.format("Z%d", math.floor(ph_pod_zoom:get())))
    else
        vdi_tram_dive_text:set(string.format("D%03.0f", -pitch * RAD_TO_DEGREE))
    end

    -- WEAPON SYSTEM FEED
    local ws = get_weapon_device()
    if ws then
        pcall(function() ws:set_target_range(tram_target_range_m) end)
        pcall(function() ws:set_target_span(10 + math.abs(cross_x) * 40) end)
    end

    -- STATUS, RELEASE, LASER
    local bomb_mode  = (ptn_release_bomb_salvo:get() > 0.5) or (ptn_release_bomb_train:get() > 0.5)
    local master_arm = (ptn_master_arm:get() > 0.5)
    local in_window  = master_arm and bomb_mode and ttr >= -1.5 and ttr <= 0.3

    -- Status text: pod warming-up takes priority over normal status
    if pod_warming then
        vdi_tram_rel:set(0)
        vdi_tram_status_text:set("POD WARM")
    elseif in_window then
        vdi_tram_rel:set(1)
        vdi_tram_status_text:set(string.format("REL %04d", math.floor(tram_target_range_m)))
    else
        vdi_tram_rel:set(0)
        if tram_world_valid then
            vdi_tram_status_text:set(string.format("DESG%04d", math.floor(tram_target_range_m)))
        elseif master_arm and bomb_mode then
            vdi_tram_status_text:set(string.format("TRCK%04d", math.floor(tram_target_range_m)))
        else
            vdi_tram_status_text:set("SAFE")
        end
    end

    -- Laser: pod controls its own laser; internal TRAM uses attack mode
    if pod_active and ph_pod_laser:get() > 0.5 then
        vdi_tram_laser:set(1)
    elseif (not pod_active) and master_arm and (attack_mode_name == "LAB TGT" or attack_mode_name == "LAB IP") then
        vdi_tram_laser:set(1)
    else
        vdi_tram_laser:set(0)
    end

    -- TARGET SYMBOL PARAMS
    vdi_tram_tgt_sym_x:set(cross_x)
    vdi_tram_tgt_sym_y:set(cross_y)
    if tram_world_valid then
        vdi_tram_tgt_sym_type:set(1)
    elseif tram_designated == 1 then
        vdi_tram_tgt_sym_type:set(2)
    else
        vdi_tram_tgt_sym_type:set(0)
    end
end

function update_radar_page(is_display)
    local visible = CURRENT_LIGHTNESS * 0.9 * is_display
    vdi_radar_enable:set(visible)

    if visible < 0.01 then
        rdr_mode:set(0)
        rdr_gstab:set(0)
        rdr_designated_param:set(0)
        rdr_steer_x:set(0)
        return
    end

    local selected_range = rdr_range_m:get()
    if selected_range < 1000 then
        selected_range = rdr_ranges[rdr_range_index]
        rdr_range_m:set(selected_range)
    end

    rdr_mode:set(1)
    rdr_cursor_az:set(clamp(rdr_cursor_az:get(), -RDR_AZ_LIMIT, RDR_AZ_LIMIT))
    rdr_cursor_range_m:set(clamp(rdr_cursor_range_m:get(), 300, selected_range))

    local stab_ok = rdr_stab_valid:get() > 0.5
    if radar_designated == 1 and radar_world_valid and stab_ok then
        local wx, walt, wz = sensor_data.getSelfCoordinates()
        local heading = sensor_data.getMagneticHeading()
        local dx = radar_world_x - wx
        local dz = radar_world_z - wz
        local ground_rng = math.sqrt(dx * dx + dz * dz)
        local rel_bearing = wrap_pi(math.atan2(dx, dz) - heading)
        rdr_cursor_az:set(clamp(rel_bearing, -RDR_AZ_LIMIT, RDR_AZ_LIMIT))
        rdr_cursor_range_m:set(clamp(ground_rng, 300, selected_range))
    elseif radar_designated == 1 and not radar_world_valid then
        set_radar_world_from_cursor()
    end

    local cursor_az = rdr_cursor_az:get()
    local cursor_range = rdr_cursor_range_m:get()
    local cursor_x = clamp(cursor_az / RDR_AZ_LIMIT, -1, 1) * 0.78
    local cursor_y = clamp(cursor_range / selected_range, 0, 1) * 1.56 - 0.78
    local steer = clamp(cursor_az / math.rad(25), -1, 1)

    rdr_cursor_x:set(cursor_x)
    rdr_cursor_y:set(cursor_y)
    rdr_target_x:set(cursor_x)
    rdr_target_y:set(cursor_y)
    rdr_steer_x:set(steer)
    rdr_designated_param:set(radar_designated)
    rdr_gstab:set((radar_designated == 1 and radar_world_valid and stab_ok) and 1 or 0)
    radar_tdc_azimuth:set(cursor_az)
    radar_tdc_range:set(cursor_range)

    local range_nm = selected_range / NM_TO_M
    local cursor_nm = cursor_range / NM_TO_M
    rdr_mode_text:set("RDR MAP")
    rdr_range_text:set(string.format("RNG %02.0f", range_nm))
    rdr_cursor_text:set(string.format("CUR %04.1f", cursor_nm))

    if not stab_ok then
        rdr_status_text:set("UNSTAB")
    elseif radar_designated == 1 then
        rdr_status_text:set(string.format("DESG %04.1f", cursor_nm))
    else
        rdr_status_text:set("GSTAB")
    end

    if radar_designated == 1 then
        hud_ccrp_target_valid:set(1)
        hud_ccrp_target_x:set(cursor_x / 0.78)
        hud_ccrp_target_y:set(cursor_y / 0.78)

        local target_range_m = cursor_range
        if radar_world_valid then
            local wx, walt, wz = sensor_data.getSelfCoordinates()
            local dx = radar_world_x - wx
            local dz = radar_world_z - wz
            local da = radar_world_alt - walt
            target_range_m = math.sqrt(dx * dx + dz * dz + da * da)
        end

        local ws = get_weapon_device()
        if ws then
            pcall(function() ws:set_target_range(target_range_m) end)
            pcall(function() ws:set_target_span(20 + math.abs(cursor_x) * 60) end)
        end
    else
        hud_ccrp_target_valid:set(0)
        hud_ccrp_target_x:set(0)
        hud_ccrp_target_y:set(0)
    end
end

function update()
    update_switch_status()
    if CURRENT_DISPLAY > 2.2 then
        if target_status[vdi_control_test][2] == SWITCH_ON then
            vdi_base_enable:set(1)
            update_base_simble(0)
        else
            vdi_base_enable:set(1)
            update_base_simble(1)
        end
    elseif CURRENT_DISPLAY > 1.2 then
        vdi_base_enable:set(1)
        update_base_simble(0)
    else
        vdi_base_enable:set(0)
        update_base_simble(0)
    end
    if CURRENT_DISPLAY == vdi_control_analog then
        if target_status[vdi_control_test][2] == SWITCH_ON then
            vdi_analog_test:set(1)
            update_AnalogPage(0)
        else
            vdi_analog_test:set(0)
            update_AnalogPage(1)
        end
    else
        update_AnalogPage(0)
    end
    if CURRENT_DISPLAY == vdi_control_tc or CURRENT_DISPLAY == vdi_control_tc_C then
        if vdi_sensor_mode == VDI_SENSOR_RADAR then
            update_tram_page(0)
            update_radar_page(1)
        else
            update_radar_page(0)
            update_tram_page(1)
        end
    else
        update_tram_page(0)
        update_radar_page(0)
    end
    if CURRENT_DISPLAY == vdi_control_tc or CURRENT_DISPLAY == vdi_control_tc_C then
        if target_status[vdi_control_test][2] == SWITCH_ON then
            vdi_tc_test:set(1)
        else
            vdi_tc_test:set(0)
        end
    else
        vdi_tc_test:set(0)
    end
end
