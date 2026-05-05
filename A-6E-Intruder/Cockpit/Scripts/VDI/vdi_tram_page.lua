dofile(LockOn_Options.script_path.."VDI/vdi_def.lua")

-- A-6E TRAM / Litening FLIR display
-- Synthetic thermal background: sky (cold/dark) → horizon → ground (warm/bright).
-- Scanlines, noise overlay, and vignette simulate an analogue FLIR tube.
-- When the ccOpticDevice receives a live sensor feed from DCS's optic
-- pipeline (requires matching 3D viewport name on the VDI screen mesh),
-- this synthetic layer will be hidden beneath the real camera image and the
-- Lua symbology below will still render on top.

local _a = aspect or 1.0   -- aspect ratio guard

-- ── Cold sky band (top third) ──────────────────────────────────────────────
local sky = CreateElement "ceMeshPoly"
sky.name = "flir_sky"
sky.primitivetype = "triangles"
sky.vertices = {{-1, _a}, {1, _a}, {1, _a*0.25}, {-1, _a*0.25}}
sky.indices = {0,1,2, 0,2,3}
sky.material = TRAM_FLIR_GRADIENT   -- very dark (cold sky in WHOT)
sky.init_pos = {0,0,0}
sky.h_clip_relation = h_clip_relations.COMPARE
sky.level = VDI_DEFAULT_NOCLIP_LEVEL - 3
sky.parent_element = "vdi_base_clip"
sky.element_params = {"VDI_TRAM_ENABLE"}
sky.controllers = {{"opacity_using_parameter", 0}}
Add(sky)

-- ── Horizon gradient band (mid) ────────────────────────────────────────────
local mid_mat = MakeMaterial(nil, {12, 22, 10, 255})
local mid = CreateElement "ceMeshPoly"
mid.name = "flir_mid"
mid.primitivetype = "triangles"
mid.vertices = {{-1, _a*0.25}, {1, _a*0.25}, {1, -_a*0.15}, {-1, -_a*0.15}}
mid.indices = {0,1,2, 0,2,3}
mid.material = mid_mat
mid.init_pos = {0,0,0}
mid.h_clip_relation = h_clip_relations.COMPARE
mid.level = VDI_DEFAULT_NOCLIP_LEVEL - 3
mid.parent_element = "vdi_base_clip"
mid.element_params = {"VDI_TRAM_ENABLE"}
mid.controllers = {{"opacity_using_parameter", 0}}
Add(mid)

-- ── Warm ground band (bottom two-thirds) ───────────────────────────────────
local gnd_mat = MakeMaterial(nil, {22, 42, 16, 255})
local gnd = CreateElement "ceMeshPoly"
gnd.name = "flir_gnd"
gnd.primitivetype = "triangles"
gnd.vertices = {{-1, -_a*0.15}, {1, -_a*0.15}, {1, -_a}, {-1, -_a}}
gnd.indices = {0,1,2, 0,2,3}
gnd.material = gnd_mat
gnd.init_pos = {0,0,0}
gnd.h_clip_relation = h_clip_relations.COMPARE
gnd.level = VDI_DEFAULT_NOCLIP_LEVEL - 3
gnd.parent_element = "vdi_base_clip"
gnd.element_params = {"VDI_TRAM_ENABLE"}
gnd.controllers = {{"opacity_using_parameter", 0}}
Add(gnd)

-- ── Scanline overlay (characteristic horizontal FLIR banding) ──────────────
-- Four evenly-spaced translucent dark bands simulate CRT tube interlacing
local scan_y_offsets = {0.55, 0.15, -0.25, -0.65}
for i, yo in ipairs(scan_y_offsets) do
    local sc = CreateElement "ceMeshPoly"
    sc.name = "flir_scan_" .. i
    sc.primitivetype = "triangles"
    sc.vertices = {{-1, yo * _a + 0.012}, {1, yo * _a + 0.012},
                   {1,  yo * _a - 0.012}, {-1, yo * _a - 0.012}}
    sc.indices = {0,1,2, 0,2,3}
    sc.material = tram_scan_material
    sc.init_pos = {0,0,0}
    sc.h_clip_relation = h_clip_relations.COMPARE
    sc.level = VDI_DEFAULT_NOCLIP_LEVEL - 2
    sc.parent_element = "vdi_base_clip"
    sc.element_params = {"VDI_TRAM_ENABLE"}
    sc.controllers = {{"opacity_using_parameter", 0}}
    Add(sc)
end

-- ── Noise / grain overlay (tinted VDI base texture) ────────────────────────
local noise = CreateElement "ceMeshPoly"
noise.name = "flir_noise"
noise.primitivetype = "triangles"
noise.vertices = {{-1, _a}, {1, _a}, {1, -_a}, {-1, -_a}}
noise.indices = {0,1,2, 0,2,3}
noise.material = tram_noise_material
noise.init_pos = {0,0,0}
noise.h_clip_relation = h_clip_relations.COMPARE
noise.level = VDI_DEFAULT_NOCLIP_LEVEL - 1
noise.parent_element = "vdi_base_clip"
noise.element_params = {"VDI_TRAM_ENABLE"}
noise.controllers = {{"opacity_using_parameter", 0}}
Add(noise)

-- ── Vignette (dark corners / edges) ────────────────────────────────────────
local vgn = CreateElement "ceMeshPoly"
vgn.name = "flir_vignette"
vgn.primitivetype = "line_loop"
local vv = {}
for i = 0, 48 do
    local a = (i / 48) * math.pi * 2
    table.insert(vv, {math.cos(a) * 1.3, math.sin(a) * 1.3 * _a})
end
vgn.vertices = vv
vgn.material = tram_vignette_material
vgn.init_pos = {0,0,0}
vgn.h_clip_relation = h_clip_relations.COMPARE
vgn.level = VDI_DEFAULT_NOCLIP_LEVEL - 1
vgn.parent_element = "vdi_base_clip"
vgn.element_params = {"VDI_TRAM_ENABLE"}
vgn.controllers = {{"opacity_using_parameter", 0}}
Add(vgn)

-- Center reticle ring
local ring = CreateElement "ceMeshPoly"
ring.name = "tram_ring"
ring.primitivetype = "line_loop"
local rv = {}
for i=0,32 do
    local a = (i/32)*math.pi*2
    table.insert(rv,{math.cos(a)*0.08,math.sin(a)*0.08})
end
ring.vertices = rv
ring.material = MakeMaterial(nil,{100,255,100,180})
ring.init_pos = {0,0,0}
ring.h_clip_relation = h_clip_relations.COMPARE
ring.level = VDI_DEFAULT_NOCLIP_LEVEL
ring.parent_element = "vdi_base_clip"
ring.element_params = {"VDI_TRAM_ENABLE"}
ring.controllers = {{"opacity_using_parameter",0}}
Add(ring)

-- Crosshair hairs (centered)
local chh = CreateElement "ceMeshPoly"
chh.name = "tram_chh"
chh.primitivetype = "lines"
chh.vertices = {{-0.12,0},{0.12,0}}
chh.material = MakeMaterial(nil,{100,255,100,180})
chh.init_pos = {0,0,0}
chh.h_clip_relation = h_clip_relations.COMPARE
chh.level = VDI_DEFAULT_NOCLIP_LEVEL
chh.parent_element = "vdi_base_clip"
chh.element_params = {"VDI_TRAM_ENABLE"}
chh.controllers = {{"opacity_using_parameter",0}}
Add(chh)

local chv = CreateElement "ceMeshPoly"
chv.name = "tram_chv"
chv.primitivetype = "lines"
chv.vertices = {{0,-0.12},{0,0.12}}
chv.material = MakeMaterial(nil,{100,255,100,180})
chv.init_pos = {0,0,0}
chv.h_clip_relation = h_clip_relations.COMPARE
chv.level = VDI_DEFAULT_NOCLIP_LEVEL
chv.parent_element = "vdi_base_clip"
chv.element_params = {"VDI_TRAM_ENABLE"}
chv.controllers = {{"opacity_using_parameter",0}}
Add(chv)

-- Movable target crosshair
local tx = CreateElement "ceMeshPoly"
tx.name = "tram_tx"
tx.primitivetype = "lines"
tx.vertices = {{-0.045,0},{0.045,0}}
tx.material = MakeMaterial(nil,{255,255,255,220})
tx.init_pos = {0,0,0}
tx.h_clip_relation = h_clip_relations.COMPARE
tx.level = VDI_DEFAULT_NOCLIP_LEVEL+1
tx.parent_element = "vdi_base_clip"
tx.element_params = {"VDI_TRAM_ENABLE","VDI_TRAM_CROSS_X","VDI_TRAM_CROSS_Y"}
tx.controllers = {{"opacity_using_parameter",0},{"move_left_right_using_parameter",1,0.8},{"move_up_down_using_parameter",2,0.8}}
Add(tx)

local ty = CreateElement "ceMeshPoly"
ty.name = "tram_ty"
ty.primitivetype = "lines"
ty.vertices = {{0,-0.045},{0,0.045}}
ty.material = MakeMaterial(nil,{255,255,255,220})
ty.init_pos = {0,0,0}
ty.h_clip_relation = h_clip_relations.COMPARE
ty.level = VDI_DEFAULT_NOCLIP_LEVEL+1
ty.parent_element = "vdi_base_clip"
ty.element_params = {"VDI_TRAM_ENABLE","VDI_TRAM_CROSS_X","VDI_TRAM_CROSS_Y"}
ty.controllers = {{"opacity_using_parameter",0},{"move_left_right_using_parameter",1,0.8},{"move_up_down_using_parameter",2,0.8}}
Add(ty)

-- Steering bar (vertical, moves left/right)
local sb = CreateElement "ceMeshPoly"
sb.name = "tram_sb"
sb.primitivetype = "triangles"
sb.vertices = {{-0.008,0.18},{0.008,0.18},{0.008,-0.18},{-0.008,-0.18}}
sb.indices = {0,1,2,0,2,3}
sb.material = MakeMaterial(nil,{255,220,50,220})
sb.init_pos = {0,0,0}
sb.h_clip_relation = h_clip_relations.COMPARE
sb.level = VDI_DEFAULT_NOCLIP_LEVEL+1
sb.parent_element = "vdi_base_clip"
sb.element_params = {"VDI_TRAM_ENABLE","VDI_TRAM_STEER_X"}
sb.controllers = {{"opacity_using_parameter",0},{"move_left_right_using_parameter",1,0.8}}
Add(sb)

-- Release cue bar (horizontal, descends)
local rc = CreateElement "ceMeshPoly"
rc.name = "tram_rc"
rc.primitivetype = "triangles"
rc.vertices = {{-0.55,0.012},{0.55,0.012},{0.55,-0.012},{-0.55,-0.012}}
rc.indices = {0,1,2,0,2,3}
rc.material = MakeMaterial(nil,{255,50,50,230})
rc.init_pos = {0,0,0}
rc.h_clip_relation = h_clip_relations.COMPARE
rc.level = VDI_DEFAULT_NOCLIP_LEVEL+1
rc.parent_element = "vdi_base_clip"
rc.element_params = {"VDI_TRAM_ENABLE","VDI_TRAM_REL_CUE_Y"}
rc.controllers = {{"opacity_using_parameter",0},{"move_up_down_using_parameter",1,0.8}}
Add(rc)

-- Target diamond (when designated)
local td = CreateElement "ceMeshPoly"
td.name = "tram_td"
td.primitivetype = "triangles"
td.vertices = {{0,0.05},{0.04,0},{0,-0.05},{-0.04,0}}
td.indices = {0,1,2,0,2,3}
td.material = MakeMaterial(nil,{255,200,50,220})
td.init_pos = {0,0,0}
td.h_clip_relation = h_clip_relations.COMPARE
td.level = VDI_DEFAULT_NOCLIP_LEVEL+1
td.parent_element = "vdi_base_clip"
td.element_params = {"VDI_TRAM_ENABLE","VDI_TRAM_TGT_SYM_X","VDI_TRAM_TGT_SYM_Y","VDI_TRAM_TGT_SYM_TYPE"}
td.controllers = {{"opacity_using_parameter",0},{"move_left_right_using_parameter",1,0.8},{"move_up_down_using_parameter",2,0.8},{"parameter_in_range",3,0.9,1.1}}
Add(td)

-- Text readouts
local mt = CreateElement "ceStringPoly"
mt.material = "font_VDI"
mt.init_pos = {-0.92,0.88}
mt.alignment = "LeftCenter"
mt.stringdefs = {0.010,0.010,0,0}
mt.formats = {"%s","%s"}
mt.element_params = {"VDI_TRAM_MODE_TEXT","VDI_TRAM_ENABLE"}
mt.controllers = {{"text_using_parameter",0},{"opacity_using_parameter",1}}
mt.collimated = true
mt.use_mipfilter = true
mt.additive_alpha = true
mt.h_clip_relation = h_clip_relations.COMPARE
mt.level = VDI_DEFAULT_NOCLIP_LEVEL+1
mt.parent_element = "vdi_base_clip"
Add(mt)

local st = CreateElement "ceStringPoly"
st.material = "font_VDI"
st.init_pos = {0.45,0.88}
st.alignment = "LeftCenter"
st.stringdefs = {0.010,0.010,0,0}
st.formats = {"%s","%s"}
st.element_params = {"VDI_TRAM_STATUS_TEXT","VDI_TRAM_ENABLE"}
st.controllers = {{"text_using_parameter",0},{"opacity_using_parameter",1}}
st.collimated = true
st.use_mipfilter = true
st.additive_alpha = true
st.h_clip_relation = h_clip_relations.COMPARE
st.level = VDI_DEFAULT_NOCLIP_LEVEL+1
st.parent_element = "vdi_base_clip"
Add(st)

local rt = CreateElement "ceStringPoly"
rt.material = "font_VDI"
rt.init_pos = {-0.85,-0.78}
rt.alignment = "LeftCenter"
rt.stringdefs = {0.011,0.011,0,0}
rt.formats = {"%s","%s"}
rt.element_params = {"VDI_TRAM_RANGE_TEXT","VDI_TRAM_ENABLE"}
rt.controllers = {{"text_using_parameter",0},{"opacity_using_parameter",1}}
rt.collimated = true
rt.use_mipfilter = true
rt.additive_alpha = true
rt.h_clip_relation = h_clip_relations.COMPARE
rt.level = VDI_DEFAULT_NOCLIP_LEVEL+1
rt.parent_element = "vdi_base_clip"
Add(rt)

local tt = CreateElement "ceStringPoly"
tt.material = "font_VDI"
tt.init_pos = {0.25,-0.78}
tt.alignment = "LeftCenter"
tt.stringdefs = {0.011,0.011,0,0}
tt.formats = {"%s","%s"}
tt.element_params = {"VDI_TRAM_TTR_TEXT","VDI_TRAM_ENABLE"}
tt.controllers = {{"text_using_parameter",0},{"opacity_using_parameter",1}}
tt.collimated = true
tt.use_mipfilter = true
tt.additive_alpha = true
tt.h_clip_relation = h_clip_relations.COMPARE
tt.level = VDI_DEFAULT_NOCLIP_LEVEL+1
tt.parent_element = "vdi_base_clip"
Add(tt)

local dt = CreateElement "ceStringPoly"
dt.material = "font_VDI"
dt.init_pos = {0.55,0.75}
dt.alignment = "LeftCenter"
dt.stringdefs = {0.009,0.009,0,0}
dt.formats = {"%s","%s"}
dt.element_params = {"VDI_TRAM_DIVE_TEXT","VDI_TRAM_ENABLE"}
dt.controllers = {{"text_using_parameter",0},{"opacity_using_parameter",1}}
dt.collimated = true
dt.use_mipfilter = true
dt.additive_alpha = true
dt.h_clip_relation = h_clip_relations.COMPARE
dt.level = VDI_DEFAULT_NOCLIP_LEVEL+1
dt.parent_element = "vdi_base_clip"
Add(dt)

-- REL / LASE indicators
local rel = CreateElement "ceStringPoly"
rel.material = "font_VDI"
rel.init_pos = {-0.09,-0.88}
rel.alignment = "LeftCenter"
rel.stringdefs = {0.013,0.013,0,0}
rel.formats = {"REL","%s"}
rel.element_params = {"VDI_TRAM_REL"}
rel.controllers = {{"text_using_parameter",0}}
rel.collimated = true
rel.use_mipfilter = true
rel.additive_alpha = true
rel.h_clip_relation = h_clip_relations.COMPARE
rel.level = VDI_DEFAULT_NOCLIP_LEVEL+1
rel.parent_element = "vdi_base_clip"
Add(rel)

local las = CreateElement "ceStringPoly"
las.material = "font_VDI"
las.init_pos = {0.55,-0.88}
las.alignment = "LeftCenter"
las.stringdefs = {0.010,0.010,0,0}
las.formats = {"LASE","%s"}
las.element_params = {"VDI_TRAM_LASER"}
las.controllers = {{"text_using_parameter",0}}
las.collimated = true
las.use_mipfilter = true
las.additive_alpha = true
las.h_clip_relation = h_clip_relations.COMPARE
las.level = VDI_DEFAULT_NOCLIP_LEVEL+1
las.parent_element = "vdi_base_clip"
Add(las)
