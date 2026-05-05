dofile(LockOn_Options.script_path.."VDI/vdi_def.lua")

-- A-6E TRAM VDI ground radar layer. Raw contacts come from avSimpleRadar;
-- the radar device normalizes them into A6E_RDR_CONTACT_* display params.

local _a = aspect or 1.0
local level_base = VDI_DEFAULT_NOCLIP_LEVEL - 2
local level_sym = VDI_DEFAULT_NOCLIP_LEVEL + 1

local function add_box(name, width, height, material, init_pos, params, controllers, level)
    local e = CreateElement "ceMeshPoly"
    e.name = name
    e.primitivetype = "triangles"
    e.vertices = {
        {-width,  height},
        { width,  height},
        { width, -height},
        {-width, -height},
    }
    e.indices = {0, 1, 2, 0, 2, 3}
    e.material = material
    e.init_pos = init_pos or {0, 0, 0}
    e.h_clip_relation = h_clip_relations.COMPARE
    e.level = level or level_sym
    e.parent_element = "vdi_base_clip"
    e.element_params = params
    e.controllers = controllers
    e.collimated = true
    e.use_mipfilter = true
    e.additive_alpha = true
    Add(e)
    return e
end

local function add_line_box(name, width, height, x, y, material, level)
    return add_box(
        name,
        width,
        height,
        material,
        {x, y, 0},
        {"VDI_RADAR_ENABLE"},
        {{"opacity_using_parameter", 0}},
        level or level_sym
    )
end

local function add_text(name, x, y, param, align, size)
    local t = CreateElement "ceStringPoly"
    t.name = name
    t.material = "font_VDI"
    t.init_pos = {x, y}
    t.alignment = align or "LeftCenter"
    t.stringdefs = {size or 0.010, size or 0.010, 0, 0}
    t.formats = {"%s", "%s"}
    t.element_params = {param, "VDI_RADAR_ENABLE"}
    t.controllers = {{"text_using_parameter", 0}, {"opacity_using_parameter", 1}}
    t.collimated = true
    t.use_mipfilter = true
    t.additive_alpha = true
    t.h_clip_relation = h_clip_relations.COMPARE
    t.level = level_sym + 1
    t.parent_element = "vdi_base_clip"
    Add(t)
    return t
end

-- Dark radar tube background.
add_box(
    "rdr_background",
    0.96,
    _a * 0.92,
    rdr_background_material,
    {0, 0, 0},
    {"VDI_RADAR_ENABLE"},
    {{"opacity_using_parameter", 0}},
    level_base
)

-- B-scope grid, wider than it is tall to fit the VDI glass.
for i, x in ipairs({-0.72, -0.36, 0, 0.36, 0.72}) do
    add_line_box("rdr_grid_v_" .. i, 0.0035, 0.78, x, 0, rdr_grid_material, level_base + 1)
end

for i, y in ipairs({-0.78, -0.39, 0, 0.39, 0.78}) do
    add_line_box("rdr_grid_h_" .. i, 0.78, 0.0035, 0, y, rdr_grid_material, level_base + 1)
end

-- Centerline and scan sweep.
add_line_box("rdr_centerline", 0.005, 0.80, 0, 0, rdr_sweep_material, level_sym)
add_box(
    "rdr_sweep",
    0.006,
    0.78,
    rdr_sweep_material,
    {0, 0, 0},
    {"VDI_RADAR_ENABLE", "A6E_RDR_SCAN_X"},
    {{"opacity_using_parameter", 0}, {"move_left_right_using_parameter", 1, 1.0}},
    level_sym
)

-- Cursor azimuth and range lines.
add_box(
    "rdr_cursor_az",
    0.005,
    0.80,
    rdr_cursor_material,
    {0, 0, 0},
    {"VDI_RADAR_ENABLE", "A6E_RDR_CURSOR_X"},
    {{"opacity_using_parameter", 0}, {"move_left_right_using_parameter", 1, 1.0}},
    level_sym + 1
)

add_box(
    "rdr_cursor_range",
    0.80,
    0.005,
    rdr_cursor_material,
    {0, 0, 0},
    {"VDI_RADAR_ENABLE", "A6E_RDR_CURSOR_Y"},
    {{"opacity_using_parameter", 0}, {"move_up_down_using_parameter", 1, 1.0}},
    level_sym + 1
)

add_box(
    "rdr_cursor_gate",
    0.030,
    0.030,
    rdr_cursor_material,
    {0, 0, 0},
    {"VDI_RADAR_ENABLE", "A6E_RDR_CURSOR_X", "A6E_RDR_CURSOR_Y"},
    {
        {"opacity_using_parameter", 0},
        {"move_left_right_using_parameter", 1, 1.0},
        {"move_up_down_using_parameter", 2, 1.0},
    },
    level_sym + 2
)

-- Computer-selected/designated target box.
local tgt = CreateElement "ceMeshPoly"
tgt.name = "rdr_target_diamond"
tgt.primitivetype = "triangles"
tgt.vertices = {{0, 0.055}, {0.045, 0}, {0, -0.055}, {-0.045, 0}}
tgt.indices = {0, 1, 2, 0, 2, 3}
tgt.material = rdr_target_material
tgt.init_pos = {0, 0, 0}
tgt.h_clip_relation = h_clip_relations.COMPARE
tgt.level = level_sym + 3
tgt.parent_element = "vdi_base_clip"
tgt.element_params = {"VDI_RADAR_ENABLE", "A6E_RDR_TARGET_X", "A6E_RDR_TARGET_Y", "A6E_RDR_DESIGNATED"}
tgt.controllers = {
    {"opacity_using_parameter", 0},
    {"move_left_right_using_parameter", 1, 1.0},
    {"move_up_down_using_parameter", 2, 1.0},
    {"parameter_in_range", 3, 0.9, 1.1},
}
tgt.collimated = true
tgt.use_mipfilter = true
tgt.additive_alpha = true
Add(tgt)

-- Contact returns.
for ia = 1, 900 do
    local idx
    if ia < 10 then
        idx = "_0" .. ia .. "_"
    else
        idx = "_" .. ia .. "_"
    end

    add_box(
        "rdr_contact" .. idx,
        0.010,
        0.010,
        rdr_contact_material,
        {0, 0, 0},
        {
            "VDI_RADAR_ENABLE",
            "A6E_RDR_CONTACT" .. idx .. "OPACITY",
            "A6E_RDR_CONTACT" .. idx .. "X",
            "A6E_RDR_CONTACT" .. idx .. "Y",
        },
        {
            {"opacity_using_parameter", 0},
            {"parameter_in_range", 1, 0.05, 1.1},
            {"move_left_right_using_parameter", 2, 1.0},
            {"move_up_down_using_parameter", 3, 1.0},
        },
        level_sym + 1
    )
end

-- Steering cue, shared with radar target handoff.
add_box(
    "rdr_steer_bar",
    0.007,
    0.17,
    rdr_target_material,
    {0, -0.58, 0},
    {"VDI_RADAR_ENABLE", "A6E_RDR_STEER_X"},
    {{"opacity_using_parameter", 0}, {"move_left_right_using_parameter", 1, 0.70}},
    level_sym + 3
)

add_text("rdr_mode_text", -0.90, 0.88, "A6E_RDR_MODE_TEXT", "LeftCenter", 0.010)
add_text("rdr_status_text", 0.30, 0.88, "A6E_RDR_STATUS_TEXT", "LeftCenter", 0.010)
add_text("rdr_range_text", -0.86, -0.86, "A6E_RDR_RANGE_TEXT", "LeftCenter", 0.011)
add_text("rdr_cursor_text", 0.12, -0.86, "A6E_RDR_CURSOR_TEXT", "LeftCenter", 0.011)
