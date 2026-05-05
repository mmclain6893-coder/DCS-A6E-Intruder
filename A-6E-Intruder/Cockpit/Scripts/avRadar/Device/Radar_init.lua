dofile(LockOn_Options.script_path.."command_defs.lua")

local NM_TO_M = 1852.0
local DEFAULT_RANGE_M = 20 * NM_TO_M
local MAX_RANGE_M = 40 * NM_TO_M
local AZ_LIMIT = math.rad(60)

range_scale = MAX_RANGE_M
TDC_range_carret_size = 5000
render_debug_info = false

perfomance =
{
    roll_compensation_limits = {0, 0},
    pitch_compensation_limits = {0, 0},

    tracking_azimuth = {-math.rad(90), math.rad(90)},
    scan_volume_azimuth = math.rad(120),
    scan_volume_elevation = math.rad(24),
    scan_beam = math.rad(10),

    max_available_distance = MAX_RANGE_M,
    dead_zone = 200.0,

    ground_clutter =
    {
        sea = {0, 0, 0},
        land = {0, 0, 0},
        artificial = {0, 0, 0},
        rays_density = 0.12,
        max_distance = MAX_RANGE_M,
    }
}

RadarSystem = GetSelf()
Sensor_Data_Raw = get_base_data()

local update_time_step = 0.02
make_default_activity(update_time_step)

Radar =
{
    mode_h = get_param_handle("RADAR_MODE"),
    szoe_h = get_param_handle("SCAN_ZONE_ORIGIN_ELEVATION"),
    szoa_h = get_param_handle("SCAN_ZONE_ORIGIN_AZIMUTH"),

    opt_pb_stab_h = get_param_handle("RADAR_PITCH_BANK_STABILIZATION"),
    opt_bank_stab_h = get_param_handle("RADAR_BANK_STABILIZATION"),
    opt_pitch_stab_h = get_param_handle("RADAR_PITCH_STABILIZATION"),

    tdc_azi_h = get_param_handle("RADAR_TDC_AZIMUTH"),
    tdc_range_h = get_param_handle("RADAR_TDC_RANGE"),
    tdc_closet_h = get_param_handle("CLOSEST_RANGE_RESPONSE"),
    tdc_rcsize_h = get_param_handle("RADAR_TDC_RANGE_CARRET_SIZE"),
    tdc_acqzone_h = get_param_handle("ACQUSITION_ZONE_VOLUME_AZIMUTH"),

    stt_azimuth_h = get_param_handle("RADAR_STT_AZIMUTH"),
    stt_elevation_h = get_param_handle("RADAR_STT_ELEVATION"),
    sz_azimuth_h = get_param_handle("SCAN_ZONE_ORIGIN_AZIMUTH"),
    sz_elevation_h = get_param_handle("SCAN_ZONE_ORIGIN_ELEVATION"),

    tdc_ele_up_h = get_param_handle("RADAR_TDC_ELEVATION_AT_RANGE_UPPER"),
    tdc_ele_down_h = get_param_handle("RADAR_TDC_ELEVATION_AT_RANGE_LOWER"),

    ws_ir_slave_azimuth_h = get_param_handle("WS_IR_MISSILE_SEEKER_DESIRED_AZIMUTH"),
    ws_ir_slave_elevation_h = get_param_handle("WS_IR_MISSILE_SEEKER_DESIRED_ELEVATION"),
    iff_status_h = get_param_handle("IFF_INTERROGATOR_STATUS"),
    bit_h = get_param_handle("RADAR_BIT"),
    antenna_pos = get_param_handle("SCAN_BEAM_AZIMUTH"),
}

local rdr_mode_h = get_param_handle("A6E_RDR_MODE")
local rdr_range_m_h = get_param_handle("A6E_RDR_RANGE_M")
local rdr_cursor_az_h = get_param_handle("A6E_RDR_CURSOR_AZ")
local rdr_cursor_range_m_h = get_param_handle("A6E_RDR_CURSOR_RANGE_M")
local rdr_stab_valid_h = get_param_handle("A6E_RDR_STAB_VALID")
local rdr_scan_x_h = get_param_handle("A6E_RDR_SCAN_X")
local rdr_contact_count_h = get_param_handle("A6E_RDR_CONTACT_COUNT")

local contact_params = {}

local function clamp(value, min_value, max_value)
    if value < min_value then return min_value end
    if value > max_value then return max_value end
    return value
end

local function contact_suffix(index)
    if index < 10 then
        return "_0" .. index .. "_"
    end
    return "_" .. index .. "_"
end

local function cache_contact_params()
    for index = 1, 900 do
        local suffix = contact_suffix(index)
        contact_params[index] =
        {
            elevation = get_param_handle("RADAR_CONTACT" .. suffix .. "ELEVATION"),
            azimuth = get_param_handle("RADAR_CONTACT" .. suffix .. "AZIMUTH"),
            range = get_param_handle("RADAR_CONTACT" .. suffix .. "RANGE"),
            time = get_param_handle("RADAR_CONTACT" .. suffix .. "TIME"),
            friendly = get_param_handle("RADAR_CONTACT" .. suffix .. "FRIENDLY"),
            x = get_param_handle("A6E_RDR_CONTACT" .. suffix .. "X"),
            y = get_param_handle("A6E_RDR_CONTACT" .. suffix .. "Y"),
            opacity = get_param_handle("A6E_RDR_CONTACT" .. suffix .. "OPACITY"),
        }
    end
end

local function set_contact_hidden(index)
    local p = contact_params[index]
    if p then
        p.opacity:set(0)
    end
end

function post_initialize()
    print_message_to_user("Radar - INIT")

    cache_contact_params()

    RadarSystem:listen_command(100)
    RadarSystem:listen_command(139)
    RadarSystem:listen_command(140)
    RadarSystem:listen_command(141)
    RadarSystem:listen_command(142)
    RadarSystem:listen_command(394)
    RadarSystem:listen_command(509)
    RadarSystem:listen_command(510)
    RadarSystem:listen_command(285)
    RadarSystem:listen_command(2025)
    RadarSystem:listen_command(2026)
    RadarSystem:listen_command(2031)
    RadarSystem:listen_command(2032)

    Radar.opt_pb_stab_h:set(1)
    Radar.opt_pitch_stab_h:set(1)
    Radar.opt_bank_stab_h:set(1)
    Radar.tdc_rcsize_h:set(TDC_range_carret_size)

    rdr_mode_h:set(0)
    rdr_range_m_h:set(DEFAULT_RANGE_M)
    rdr_cursor_az_h:set(0)
    rdr_cursor_range_m_h:set(DEFAULT_RANGE_M * 0.45)
    rdr_stab_valid_h:set(1)
    rdr_scan_x_h:set(0)
    rdr_contact_count_h:set(0)
end

function SetCommand(command, value)
    if command == 141 and value == 0.0 then
        Radar.sz_elevation_h:set(Radar.sz_elevation_h:get() + 0.003)
    elseif command == 142 and value == 0.0 then
        Radar.sz_elevation_h:set(Radar.sz_elevation_h:get() - 0.003)
    elseif command == 139 and value == 0.0 then
        Radar.sz_azimuth_h:set(Radar.sz_azimuth_h:get() + 0.003)
    elseif command == 140 and value == 0.0 then
        Radar.sz_azimuth_h:set(Radar.sz_azimuth_h:get() - 0.003)
    elseif command == 2032 then
        rdr_cursor_range_m_h:set(rdr_cursor_range_m_h:get() - value * 200000)
    elseif command == 2031 then
        rdr_cursor_az_h:set(rdr_cursor_az_h:get() + value * 10)
    end

    rdr_cursor_range_m_h:set(clamp(rdr_cursor_range_m_h:get(), 300, math.max(rdr_range_m_h:get(), 1000)))
    rdr_cursor_az_h:set(clamp(rdr_cursor_az_h:get(), -AZ_LIMIT, AZ_LIMIT))
    Radar.tdc_range_h:set(rdr_cursor_range_m_h:get())
    Radar.tdc_azi_h:set(rdr_cursor_az_h:get())
end

local radar_scan_pos = 0
local radar_scan_dir = 1

local function update_stabilization()
    local roll = math.abs(Sensor_Data_Raw.getRoll())
    local pitch = math.abs(Sensor_Data_Raw.getPitch())
    local stable = (roll <= math.rad(25)) and (pitch <= math.rad(17))

    if stable then
        Radar.opt_pb_stab_h:set(1)
        Radar.opt_pitch_stab_h:set(1)
        Radar.opt_bank_stab_h:set(1)
        rdr_stab_valid_h:set(1)
    else
        Radar.opt_pb_stab_h:set(0)
        Radar.opt_pitch_stab_h:set(0)
        Radar.opt_bank_stab_h:set(0)
        rdr_stab_valid_h:set(0)
    end
end

function update_scan_result()
    local count = 0
    local range_m = clamp(rdr_range_m_h:get(), 5 * NM_TO_M, MAX_RANGE_M)

    for index = 1, 900 do
        local p = contact_params[index]
        local contact_time = p.time:get()
        local contact_range = p.range:get()
        local contact_az = p.azimuth:get()

        if contact_time > 0 and contact_time < 0.82 and contact_range >= 200 and contact_range <= range_m and math.abs(contact_az) <= AZ_LIMIT then
            local x = clamp(contact_az / AZ_LIMIT, -1, 1) * 0.78
            local y = clamp(contact_range / range_m, 0, 1) * 1.56 - 0.78
            local fade = clamp(1.0 - (contact_time / 0.82), 0.25, 1.0)

            p.x:set(x)
            p.y:set(y)
            p.opacity:set(fade)
            count = count + 1
        else
            set_contact_hidden(index)
        end

        if index == 1 then
            Radar.tdc_ele_up_h:set(contact_time)
        elseif index == 800 then
            Radar.tdc_ele_down_h:set(contact_time)
        end
    end

    rdr_contact_count_h:set(count)
    get_param_handle("BASIC_GS_DIS"):set(count)
end

function update()
    update_stabilization()

    local ag_mode = rdr_mode_h:get()
    local range_m = clamp(rdr_range_m_h:get(), 5 * NM_TO_M, MAX_RANGE_M)
    rdr_range_m_h:set(range_m)
    rdr_cursor_range_m_h:set(clamp(rdr_cursor_range_m_h:get(), 300, range_m))
    rdr_cursor_az_h:set(clamp(rdr_cursor_az_h:get(), -AZ_LIMIT, AZ_LIMIT))
    Radar.tdc_range_h:set(rdr_cursor_range_m_h:get())
    Radar.tdc_azi_h:set(rdr_cursor_az_h:get())

    if ag_mode > 0.5 then
        Radar.mode_h:set(1)
        Radar.sz_elevation_h:set(math.rad(-6))

        radar_scan_pos = radar_scan_pos + radar_scan_dir * math.rad(2.5)
        if radar_scan_pos > AZ_LIMIT then
            radar_scan_pos = AZ_LIMIT
            radar_scan_dir = -1
            update_scan_result()
        elseif radar_scan_pos < -AZ_LIMIT then
            radar_scan_pos = -AZ_LIMIT
            radar_scan_dir = 1
            update_scan_result()
        end
    else
        Radar.mode_h:set(0)
        radar_scan_pos = 0
        radar_scan_dir = 1
        for index = 1, 900 do
            set_contact_hidden(index)
        end
        rdr_contact_count_h:set(0)
    end

    Radar.antenna_pos:set(radar_scan_pos)
    rdr_scan_x_h:set(clamp(radar_scan_pos / AZ_LIMIT, -1, 1) * 0.78)
end

need_to_be_closed = false
