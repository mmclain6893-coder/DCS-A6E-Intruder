dofile(LockOn_Options.script_path.."HUD/Indicator/hud_def.lua")

local fd_move_multi = 0.1

local HUD_ADI_rot                   = CreateElement "ceSimple"
HUD_ADI_rot.name                    = "HUD_ADI_rot"
HUD_ADI_rot.init_pos                = {0, 0, default_hud_z_offset}
HUD_ADI_rot.element_params          = {"HUD_ADI_ROT","HUD_ADI_MOVX","HUD_FD_Y"}
HUD_ADI_rot.controllers             = {{"rotate_using_parameter",0,1},{"move_left_right_using_parameter",1,fd_move_multi},{"move_up_down_using_parameter",2,fd_move_multi},}
HUD_ADI_rot.collimated	            = true
HUD_ADI_rot.use_mipfilter           = true
HUD_ADI_rot.additive_alpha          = true
HUD_ADI_rot.h_clip_relation         = h_clip_relations.COMPARE
HUD_ADI_rot.level                   = HUD_DEFAULT_NOCLIP_LEVEL
HUD_ADI_rot.parent_element	        = "hud_base_clip"
HUD_ADI_rot.isvisible               = false
Add(HUD_ADI_rot)

local HUD_ADI_mov                   = CreateElement "ceSimple"
HUD_ADI_mov.name                    = "HUD_ADI_mov"
HUD_ADI_mov.init_pos                = {0, 0, 0}
HUD_ADI_mov.element_params          = {"HUD_ADI_MOVY","HUD_ADI_MOVX_2","ADI_LINE_GROUP",}
HUD_ADI_mov.controllers             = {{"move_up_down_using_parameter",0,0.9},{"move_left_right_using_parameter",1,0.1},{"opacity_using_parameter",2},}
HUD_ADI_mov.collimated	            = true
HUD_ADI_mov.use_mipfilter           = true
HUD_ADI_mov.additive_alpha          = true
HUD_ADI_mov.h_clip_relation         = h_clip_relations.COMPARE
HUD_ADI_mov.level                   = HUD_DEFAULT_NOCLIP_LEVEL
HUD_ADI_mov.parent_element	        = "HUD_ADI_rot"
HUD_ADI_mov.isvisible               = false
Add(HUD_ADI_mov)

local flight_dire_ind 				     = CreateElement "ceTexPoly"
flight_dire_ind.vertices                 = hud_vert_gen(415,280)
flight_dire_ind.indices                  = {0,1,2,2,3,0}
flight_dire_ind.tex_coords               = tex_coord_gen(385,680,415,280,2000,2000)
flight_dire_ind.material                 = basic_HUD_material
flight_dire_ind.name 			         = create_guid_string()
flight_dire_ind.init_pos                 = {0, 0, default_hud_z_offset}
flight_dire_ind.init_rot		         = {0, 0, 30}
flight_dire_ind.collimated	             = true
flight_dire_ind.element_params           = {"ADI_LINE_GROUP","HUD_ADI_MOVX","HUD_FD_Y"}
flight_dire_ind.controllers              = {{"opacity_using_parameter",0},{"move_left_right_using_parameter",1,fd_move_multi},{"move_up_down_using_parameter",2,fd_move_multi},}
flight_dire_ind.use_mipfilter            = true
flight_dire_ind.additive_alpha           = true
flight_dire_ind.h_clip_relation          = h_clip_relations.COMPARE
flight_dire_ind.level                    = HUD_DEFAULT_NOCLIP_LEVEL
flight_dire_ind.parent_element	         = "hud_base_clip"
Add(flight_dire_ind)

local speed_dis_box 				    = CreateElement "ceTexPoly"
speed_dis_box.vertices                  = hud_vert_gen(670,220)
speed_dis_box.indices                   = {0,1,2,2,3,0}
speed_dis_box.tex_coords                = tex_coord_gen(395,495,425,145,2000,2000)
speed_dis_box.material                  = basic_HUD_material
speed_dis_box.name 			            = create_guid_string()
speed_dis_box.init_pos                  = {-1 , 0.2 , default_hud_z_offset}
speed_dis_box.init_rot		            = {0, 0, default_hud_rot_offset}
speed_dis_box.collimated	            = true
speed_dis_box.use_mipfilter             = true
speed_dis_box.additive_alpha            = true
speed_dis_box.h_clip_relation           = h_clip_relations.COMPARE
speed_dis_box.level                     = HUD_DEFAULT_NOCLIP_LEVEL
speed_dis_box.parent_element	        = "hud_base_clip"
Add(speed_dis_box)

local speed_dis_text             = CreateElement "ceStringPoly"
speed_dis_text.material          = "hud_font_base"
speed_dis_text.init_pos          = {-1 + 320 / 2000 , 0.2 , default_hud_z_offset}
speed_dis_text.alignment         = "RightCenter"
speed_dis_text.stringdefs        = {1.2*0.010,1.2 * 0.010, 0, 0}
speed_dis_text.formats           = {"%.0f","%s"}
speed_dis_text.element_params    = {"HUD_SPEED_DIS"}
speed_dis_text.controllers       = {{"text_using_parameter",0},}
speed_dis_text.collimated        = true
speed_dis_text.use_mipfilter     = true
speed_dis_text.additive_alpha    = true
speed_dis_text.isvisible		 = true
speed_dis_text.h_clip_relation   = h_clip_relations.COMPARE
speed_dis_text.level			 = HUD_DEFAULT_NOCLIP_LEVEL
speed_dis_text.parent_element    = "hud_base_clip"
Add(speed_dis_text)

local HUD_speed_bar_ctrl                   = CreateElement "ceSimple"
HUD_speed_bar_ctrl.name                    = "HUD_speed_bar_ctrl"
HUD_speed_bar_ctrl.init_pos                = {0, 0, 0}
HUD_speed_bar_ctrl.element_params          = {"HUD_SPEED_DIS"}
HUD_speed_bar_ctrl.controllers             = {{"move_up_down_using_parameter",0,-0.00083871},}
HUD_speed_bar_ctrl.collimated	           = true
HUD_speed_bar_ctrl.use_mipfilter           = true
HUD_speed_bar_ctrl.additive_alpha          = true
HUD_speed_bar_ctrl.h_clip_relation         = h_clip_relations.COMPARE
HUD_speed_bar_ctrl.level                   = HUD_DEFAULT_LEVEL
HUD_speed_bar_ctrl.parent_element	       = "speed_move_clip"
HUD_speed_bar_ctrl.isvisible               = false
Add(HUD_speed_bar_ctrl)

local default_speed_bar_length = 3250
local count_i

for count_i = 1,12 do
    local HUD_speed_bar 				   = CreateElement "ceTexPoly"
    HUD_speed_bar.vertices                 = hud_vert_gen(150,default_speed_bar_length)
    HUD_speed_bar.indices                  = {0,1,2,2,3,0}
    HUD_speed_bar.tex_coords               = mirror_tex_coord_gen(0,10,75,1260,2000,2000)
    HUD_speed_bar.material                 = basic_HUD_material
    HUD_speed_bar.name 			           = create_guid_string()
    HUD_speed_bar.init_pos                 = {91/2000, (default_speed_bar_length / 2 + default_speed_bar_length * (count_i - 1)) / 2000, 0}
    HUD_speed_bar.init_rot		           = {0, 0, 0}
    HUD_speed_bar.collimated	           = true
    HUD_speed_bar.use_mipfilter            = true
    HUD_speed_bar.additive_alpha           = true
    HUD_speed_bar.h_clip_relation          = h_clip_relations.COMPARE
    HUD_speed_bar.level                    = HUD_DEFAULT_LEVEL
    HUD_speed_bar.parent_element	       = "HUD_speed_bar_ctrl"
    Add(HUD_speed_bar)
end

for count_i = 0,60 do
    local speed_dis_text             = CreateElement "ceStringPoly"
    speed_dis_text.material          = "hud_font_base"
    speed_dis_text.init_pos          = {- 38/2000, count_i * 812.5 / 2000}
    speed_dis_text.alignment         = "RightCenter"
    speed_dis_text.stringdefs        = {1 * 0.010,1 * 0.010, 0, 0}
    speed_dis_text.formats           = {tostring(count_i * 5),"%s"}
    speed_dis_text.element_params    = {"HUD_DIS_ENABLE"}
    speed_dis_text.controllers       = {{"text_using_parameter",0},}
    speed_dis_text.collimated        = true
    speed_dis_text.use_mipfilter     = true
    speed_dis_text.additive_alpha    = true
    speed_dis_text.isvisible		 = true
    speed_dis_text.h_clip_relation   = h_clip_relations.COMPARE
    speed_dis_text.level			 = HUD_DEFAULT_LEVEL
    speed_dis_text.parent_element    = "HUD_speed_bar_ctrl"
    Add(speed_dis_text)
end

local HUD_altitude_bar_ctrl                   = CreateElement "ceSimple"
HUD_altitude_bar_ctrl.name                    = "HUD_altitude_bar_ctrl"
HUD_altitude_bar_ctrl.init_pos                = {0, 0, 0}
HUD_altitude_bar_ctrl.element_params          = {"HUD_ALT_DIS"}
HUD_altitude_bar_ctrl.controllers             = {{"move_up_down_using_parameter",0,-0.000083871},}
HUD_altitude_bar_ctrl.collimated	           = true
HUD_altitude_bar_ctrl.use_mipfilter           = true
HUD_altitude_bar_ctrl.additive_alpha          = true
HUD_altitude_bar_ctrl.h_clip_relation         = h_clip_relations.COMPARE
HUD_altitude_bar_ctrl.level                   = HUD_DEFAULT_LEVEL
HUD_altitude_bar_ctrl.parent_element	       = "altitude_move_clip"
HUD_altitude_bar_ctrl.isvisible               = false
Add(HUD_altitude_bar_ctrl)

local default_speed_bar_length = 3250
local count_i

for count_i = 1,24 do
    local HUD_altitude_bar 				   = CreateElement "ceTexPoly"
    HUD_altitude_bar.vertices                 = hud_vert_gen(150,default_speed_bar_length)
    HUD_altitude_bar.indices                  = {0,1,2,2,3,0}
    HUD_altitude_bar.tex_coords               = tex_coord_gen(0,10,75,1260,2000,2000)
    HUD_altitude_bar.material                 = basic_HUD_material
    HUD_altitude_bar.name 			           = create_guid_string()
    HUD_altitude_bar.init_pos                 = {-91/2000, (default_speed_bar_length / 2 + default_speed_bar_length * (count_i - 1)) / 2000, 0}
    HUD_altitude_bar.init_rot		           = {0, 0, 0}
    HUD_altitude_bar.collimated	           = true
    HUD_altitude_bar.use_mipfilter            = true
    HUD_altitude_bar.additive_alpha           = true
    HUD_altitude_bar.h_clip_relation          = h_clip_relations.COMPARE
    HUD_altitude_bar.level                    = HUD_DEFAULT_LEVEL
    HUD_altitude_bar.parent_element	       = "HUD_altitude_bar_ctrl"
    Add(HUD_altitude_bar)
end

for count_i = 0,120 do
    local altitude_dis_text             = CreateElement "ceStringPoly"
    altitude_dis_text.material          = "hud_font_base"
    altitude_dis_text.init_pos          = { 38/2000, count_i * 812.5 / 2000}
    altitude_dis_text.alignment         = "LeftCenter"
    altitude_dis_text.stringdefs        = {1 * 0.010,1 * 0.010, 0, 0}
    altitude_dis_text.formats           = {tostring(count_i * 5),"%s"}
    altitude_dis_text.element_params    = {"HUD_DIS_ENABLE"}
    altitude_dis_text.controllers       = {{"text_using_parameter",0},}
    altitude_dis_text.collimated        = true
    altitude_dis_text.use_mipfilter     = true
    altitude_dis_text.additive_alpha    = true
    altitude_dis_text.isvisible		 = true
    altitude_dis_text.h_clip_relation   = h_clip_relations.COMPARE
    altitude_dis_text.level			 = HUD_DEFAULT_LEVEL
    altitude_dis_text.parent_element    = "HUD_altitude_bar_ctrl"
    Add(altitude_dis_text)
end

local alt_dis_box 				    = CreateElement "ceTexPoly"
alt_dis_box.vertices                  = hud_vert_gen(790,220)
alt_dis_box.indices                   = {0,1,2,2,3,0}
alt_dis_box.tex_coords                = tex_coord_gen(1145,495,500,145,2000,2000)
alt_dis_box.material                  = basic_HUD_material
alt_dis_box.name 			            = create_guid_string()
alt_dis_box.init_pos                  = {1 , 0.2 , default_hud_z_offset}
alt_dis_box.init_rot		            = {0, 0, default_hud_rot_offset}
alt_dis_box.collimated	            = true
alt_dis_box.use_mipfilter             = true
alt_dis_box.additive_alpha            = true
alt_dis_box.h_clip_relation           = h_clip_relations.COMPARE
alt_dis_box.level                     = HUD_DEFAULT_NOCLIP_LEVEL
alt_dis_box.parent_element	        = "hud_base_clip"
Add(alt_dis_box)

local heading_tag 				        = CreateElement "ceTexPoly"
heading_tag.vertices                    = hud_vert_gen(20,100)
heading_tag.indices                     = {0,1,2,2,3,0}
heading_tag.tex_coords                  = tex_coord_gen(280,760,8,70,2000,2000)
heading_tag.material                    = basic_HUD_material
heading_tag.name 			            = create_guid_string()
heading_tag.init_pos                    = {0 , 1845/2000 , default_hud_z_offset}
heading_tag.init_rot		            = {0, 0, default_hud_rot_offset}
heading_tag.collimated	                = true
heading_tag.use_mipfilter               = true
heading_tag.additive_alpha              = true
heading_tag.h_clip_relation             = h_clip_relations.COMPARE
heading_tag.level                       = HUD_DEFAULT_NOCLIP_LEVEL
heading_tag.parent_element	            = "hud_base_clip"
Add(heading_tag)

local alt_dis_text             = CreateElement "ceStringPoly"
alt_dis_text.material          = "hud_font_base"
alt_dis_text.init_pos          = {1 - 375 / 2000 , 0.2 , default_hud_z_offset}
alt_dis_text.alignment         = "LeftCenter"
alt_dis_text.stringdefs        = {1.2*0.010,1.2 * 0.010, 0, 0}
alt_dis_text.formats           = {"%.0f","%s"}
alt_dis_text.element_params    = {"HUD_ALT_DIS"}
alt_dis_text.controllers       = {{"text_using_parameter",0},}
alt_dis_text.collimated        = true
alt_dis_text.use_mipfilter     = true
alt_dis_text.additive_alpha    = true
alt_dis_text.isvisible		 = true
alt_dis_text.h_clip_relation   = h_clip_relations.COMPARE
alt_dis_text.level			 = HUD_DEFAULT_NOCLIP_LEVEL
alt_dis_text.parent_element    = "hud_base_clip"
Add(alt_dis_text)

local G_level_dis_box             = CreateElement "ceStringPoly"
G_level_dis_box.material          = "hud_font_base"
G_level_dis_box.init_pos          = {-1800/2000, 2140/2000}
G_level_dis_box.alignment         = "LeftCenter"
G_level_dis_box.stringdefs        = {0.9*0.010,0.9 * 0.010, 0, 0}
G_level_dis_box.formats           = {"G %.1f","%s"}
G_level_dis_box.element_params    = {"HUD_G_DIS"}
G_level_dis_box.controllers       = {{"text_using_parameter",0},}
G_level_dis_box.collimated        = true
G_level_dis_box.use_mipfilter     = true
G_level_dis_box.additive_alpha    = true
G_level_dis_box.isvisible		 = true
G_level_dis_box.h_clip_relation   = h_clip_relations.COMPARE
G_level_dis_box.level			 = HUD_DEFAULT_NOCLIP_LEVEL
G_level_dis_box.parent_element    = "hud_base_clip"
Add(G_level_dis_box)

local AOA_dis_box             = CreateElement "ceStringPoly"
AOA_dis_box.material          = "hud_font_base"
AOA_dis_box.init_pos          = {-1800/2000, 2000/2000}
AOA_dis_box.alignment         = "LeftCenter"
AOA_dis_box.stringdefs        = {0.9*0.010,0.9 * 0.010, 0, 0}
AOA_dis_box.formats           = {"\24  %.0f","%s"}
AOA_dis_box.element_params    = {"HUD_AOA_DIS"}
AOA_dis_box.controllers       = {{"text_using_parameter",0},}
AOA_dis_box.collimated        = true
AOA_dis_box.use_mipfilter     = true
AOA_dis_box.additive_alpha    = true
AOA_dis_box.isvisible		 = true
AOA_dis_box.h_clip_relation   = h_clip_relations.COMPARE
AOA_dis_box.level			 = HUD_DEFAULT_NOCLIP_LEVEL
AOA_dis_box.parent_element    = "hud_base_clip"
Add(AOA_dis_box)

local magnitude_dis_text             = CreateElement "ceStringPoly"
magnitude_dis_text.material          = "hud_font_base"
magnitude_dis_text.init_pos          = {0, 2500/2000}
magnitude_dis_text.alignment         = "CenterCenter"
magnitude_dis_text.stringdefs        = {1*0.010,1 * 0.010, 0, 0}
magnitude_dis_text.formats           = {"%.0f","%s"}
magnitude_dis_text.element_params    = {"HUD_HDG_DIS"}
magnitude_dis_text.controllers       = {{"text_using_parameter",0},}
magnitude_dis_text.collimated        = true
magnitude_dis_text.use_mipfilter     = true
magnitude_dis_text.additive_alpha    = true
magnitude_dis_text.isvisible		 = true
magnitude_dis_text.h_clip_relation   = h_clip_relations.COMPARE
magnitude_dis_text.level			 = HUD_DEFAULT_NOCLIP_LEVEL
magnitude_dis_text.parent_element    = "hud_base_clip"
Add(magnitude_dis_text)

local default_heading_bar_length = 8500

local HUD_heading_bar_ctrl                   = CreateElement "ceSimple"
HUD_heading_bar_ctrl.name                    = "HUD_heading_bar_ctrl"
HUD_heading_bar_ctrl.init_pos                = {0, 0, 0}
HUD_heading_bar_ctrl.element_params          = {"HUD_HDG_MOV"}
HUD_heading_bar_ctrl.controllers             = {{"move_left_right_using_parameter",0,0.06377 * default_heading_bar_length / 5000},}
HUD_heading_bar_ctrl.collimated	             = true
HUD_heading_bar_ctrl.use_mipfilter           = true
HUD_heading_bar_ctrl.additive_alpha          = true
HUD_heading_bar_ctrl.h_clip_relation         = h_clip_relations.COMPARE
HUD_heading_bar_ctrl.level                   = HUD_DEFAULT_LEVEL
HUD_heading_bar_ctrl.parent_element	         = "heading_move_clip"
HUD_heading_bar_ctrl.isvisible               = false
Add(HUD_heading_bar_ctrl)

for count_i = 1,11 do
    local HUD_heading_bar 				     = CreateElement "ceTexPoly"
    HUD_heading_bar.vertices                 = hud_vert_gen(default_heading_bar_length,150)
    HUD_heading_bar.indices                  = {0,1,2,2,3,0}
    HUD_heading_bar.tex_coords               = tex_coord_gen(0,1930,1260,70,2000,2000)
    HUD_heading_bar.material                 = basic_HUD_material
    HUD_heading_bar.name 			         = create_guid_string()
    HUD_heading_bar.init_pos                 = {(default_heading_bar_length * (count_i - 6)) / 2000, -75 / 2000 , 0}
    HUD_heading_bar.init_rot		         = {0, 0, 0}
    HUD_heading_bar.collimated	             = true
    HUD_heading_bar.use_mipfilter            = true
    HUD_heading_bar.additive_alpha           = true
    HUD_heading_bar.h_clip_relation          = h_clip_relations.COMPARE
    HUD_heading_bar.level                    = HUD_DEFAULT_LEVEL
    HUD_heading_bar.parent_element	         = "HUD_heading_bar_ctrl"
    Add(HUD_heading_bar)
end

local heading_temp

for count_i = -22,22 do
    if  count_i < 0 then
        heading_temp = 36 + count_i
    elseif count_i >= 0 then
        heading_temp = count_i
    end
    local heading_dis_text             = CreateElement "ceStringPoly"
    heading_dis_text.material          = "hud_font_base"
    heading_dis_text.init_pos          = { count_i * default_heading_bar_length / 4 / 2000 , 20/2000}
    heading_dis_text.alignment         = "CenterCenter"
    heading_dis_text.stringdefs        = {1 * 0.010,1 * 0.010, 0, 0}
    heading_dis_text.formats           = {tostring(heading_temp),"%s"}
    heading_dis_text.element_params    = {"HUD_DIS_ENABLE"}
    heading_dis_text.controllers       = {{"text_using_parameter",0},}
    heading_dis_text.collimated        = true
    heading_dis_text.use_mipfilter     = true
    heading_dis_text.additive_alpha    = true
    heading_dis_text.isvisible		   = true
    heading_dis_text.h_clip_relation   = h_clip_relations.COMPARE
    heading_dis_text.level			   = HUD_DEFAULT_LEVEL
    heading_dis_text.parent_element    = "HUD_heading_bar_ctrl"
    Add(heading_dis_text)
end

local Mach_dis_box             = CreateElement "ceStringPoly"
Mach_dis_box.material          = "hud_font_base"
Mach_dis_box.init_pos          = {-2000/2000, -900/2000}
Mach_dis_box.alignment         = "LeftCenter"
Mach_dis_box.stringdefs        = {0.85*0.010,0.85 * 0.010, 0, 0}
Mach_dis_box.formats           = {"M %.2f","%s"}
Mach_dis_box.element_params    = {"HUD_MACH_DIS"}
Mach_dis_box.controllers       = {{"text_using_parameter",0},}
Mach_dis_box.collimated        = true
Mach_dis_box.use_mipfilter     = true
Mach_dis_box.additive_alpha    = true
Mach_dis_box.isvisible		 = true
Mach_dis_box.h_clip_relation   = h_clip_relations.COMPARE
Mach_dis_box.level			 = HUD_DEFAULT_NOCLIP_LEVEL
Mach_dis_box.parent_element    = "hud_base_clip"
Add(Mach_dis_box)

local Ralt_dis_box             = CreateElement "ceStringPoly"
Ralt_dis_box.material          = "hud_font_base"
Ralt_dis_box.init_pos          = {1500/2000, -900/2000}
Ralt_dis_box.alignment         = "LeftCenter"
Ralt_dis_box.stringdefs        = {0.85*0.010,0.85 * 0.010, 0, 0}
Ralt_dis_box.formats           = {"RA %.0f","%s"}
Ralt_dis_box.element_params    = {"HUD_RALT_DIS"}
Ralt_dis_box.controllers       = {{"text_using_parameter",0},}
Ralt_dis_box.collimated        = true
Ralt_dis_box.use_mipfilter     = true
Ralt_dis_box.additive_alpha    = true
Ralt_dis_box.isvisible		 = true
Ralt_dis_box.h_clip_relation   = h_clip_relations.COMPARE
Ralt_dis_box.level			 = HUD_DEFAULT_NOCLIP_LEVEL
Ralt_dis_box.parent_element    = "hud_base_clip"
Add(Ralt_dis_box)

local LN2_dis_box             = CreateElement "ceStringPoly"
LN2_dis_box.material          = "hud_font_base"
LN2_dis_box.init_pos          = {-2000/2000, -1500/2000}
LN2_dis_box.alignment         = "LeftCenter"
LN2_dis_box.stringdefs        = {0.8*0.010,0.8 * 0.010, 0, 0}
LN2_dis_box.formats           = {"LN2 %.0f","%s"}
LN2_dis_box.element_params    = {"HUD_LN2_DIS"}
LN2_dis_box.controllers       = {{"text_using_parameter",0},}
LN2_dis_box.collimated        = true
LN2_dis_box.use_mipfilter     = true
LN2_dis_box.additive_alpha    = true
LN2_dis_box.isvisible		 = true
LN2_dis_box.h_clip_relation   = h_clip_relations.COMPARE
LN2_dis_box.level			 = HUD_DEFAULT_NOCLIP_LEVEL
LN2_dis_box.parent_element    = "hud_base_clip"
Add(LN2_dis_box)

local RN2_dis_box             = CreateElement "ceStringPoly"
RN2_dis_box.material          = "hud_font_base"
RN2_dis_box.init_pos          = {-2000/2000, -1640/2000}
RN2_dis_box.alignment         = "LeftCenter"
RN2_dis_box.stringdefs        = {0.8*0.010,0.8 * 0.010, 0, 0}
RN2_dis_box.formats           = {"RN2 %.0f","%s"}
RN2_dis_box.element_params    = {"HUD_RN2_DIS"}
RN2_dis_box.controllers       = {{"text_using_parameter",0},}
RN2_dis_box.collimated        = true
RN2_dis_box.use_mipfilter     = true
RN2_dis_box.additive_alpha    = true
RN2_dis_box.isvisible		 = true
RN2_dis_box.h_clip_relation   = h_clip_relations.COMPARE
RN2_dis_box.level			 = HUD_DEFAULT_NOCLIP_LEVEL
RN2_dis_box.parent_element    = "hud_base_clip"
Add(RN2_dis_box)

local GM_dis_box             = CreateElement "ceStringPoly"
GM_dis_box.material          = "hud_font_base"
GM_dis_box.init_pos          = {-2000/2000, -1780/2000}
GM_dis_box.alignment         = "LeftCenter"
GM_dis_box.stringdefs        = {0.8*0.010,0.8 * 0.010, 0, 0}
GM_dis_box.formats           = {"GM %.0f","%s"}
GM_dis_box.element_params    = {"HUD_GM_DIS"}
GM_dis_box.controllers       = {{"text_using_parameter",0},}
GM_dis_box.collimated        = true
GM_dis_box.use_mipfilter     = true
GM_dis_box.additive_alpha    = true
GM_dis_box.isvisible		 = true
GM_dis_box.h_clip_relation   = h_clip_relations.COMPARE
GM_dis_box.level			 = HUD_DEFAULT_NOCLIP_LEVEL
GM_dis_box.parent_element    = "hud_base_clip"
Add(GM_dis_box)

local nav_line1_dis_text             = CreateElement "ceStringPoly"
nav_line1_dis_text.material          = "hud_font_base"
nav_line1_dis_text.init_pos          = {1400/2000, -1500/2000}
nav_line1_dis_text.alignment         = "LeftCenter"
nav_line1_dis_text.stringdefs        = {0.7*0.010,0.7 * 0.010, 0, 0}
nav_line1_dis_text.formats           = {"%s","%s"}
nav_line1_dis_text.element_params    = {"HUD_NAV_DATA_1_DIS"}
nav_line1_dis_text.controllers       = {{"text_using_parameter",0},}
nav_line1_dis_text.collimated        = true
nav_line1_dis_text.use_mipfilter     = true
nav_line1_dis_text.additive_alpha    = true
nav_line1_dis_text.isvisible		 = true
nav_line1_dis_text.h_clip_relation   = h_clip_relations.COMPARE
nav_line1_dis_text.level			 = HUD_DEFAULT_NOCLIP_LEVEL
nav_line1_dis_text.parent_element    = "hud_base_clip"
Add(nav_line1_dis_text)

local nav_line2_dis_text             = CreateElement "ceStringPoly"
nav_line2_dis_text.material          = "hud_font_base"
nav_line2_dis_text.init_pos          = {1400/2000, -1640/2000}
nav_line2_dis_text.alignment         = "LeftCenter"
nav_line2_dis_text.stringdefs        = {0.7*0.010,0.7 * 0.010, 0, 0}
nav_line2_dis_text.formats           = {"%s","%s"}
nav_line2_dis_text.element_params    = {"HUD_NAV_DATA_2_DIS"}
nav_line2_dis_text.controllers       = {{"text_using_parameter",0},}
nav_line2_dis_text.collimated        = true
nav_line2_dis_text.use_mipfilter     = true
nav_line2_dis_text.additive_alpha    = true
nav_line2_dis_text.isvisible		 = true
nav_line2_dis_text.h_clip_relation   = h_clip_relations.COMPARE
nav_line2_dis_text.level			 = HUD_DEFAULT_NOCLIP_LEVEL
nav_line2_dis_text.parent_element    = "hud_base_clip"
Add(nav_line2_dis_text)

local nav_line3_dis_text             = CreateElement "ceStringPoly"
nav_line3_dis_text.material          = "hud_font_base"
nav_line3_dis_text.init_pos          = {1400/2000, -1780/2000}
nav_line3_dis_text.alignment         = "LeftCenter"
nav_line3_dis_text.stringdefs        = {0.7*0.010,0.7 * 0.010, 0, 0}
nav_line3_dis_text.formats           = {"%s","%s"}
nav_line3_dis_text.element_params    = {"HUD_NAV_DATA_3_DIS"}
nav_line3_dis_text.controllers       = {{"text_using_parameter",0},}
nav_line3_dis_text.collimated        = true
nav_line3_dis_text.use_mipfilter     = true
nav_line3_dis_text.additive_alpha    = true
nav_line3_dis_text.isvisible		 = true
nav_line3_dis_text.h_clip_relation   = h_clip_relations.COMPARE
nav_line3_dis_text.level			 = HUD_DEFAULT_NOCLIP_LEVEL
nav_line3_dis_text.parent_element    = "hud_base_clip"
Add(nav_line3_dis_text)

local level_line 				    = CreateElement "ceTexPoly"
level_line.vertices                 = hud_vert_gen(3000,150)
level_line.indices                  = {0,1,2,2,3,0}
level_line.tex_coords               = tex_coord_gen(385,370,1280,90,2000,2000)
level_line.material                 = basic_HUD_material
level_line.name 			        = create_guid_string()
level_line.init_pos                 = {0, 0, 0}
level_line.init_rot		            = {0, 0, 30}
level_line.collimated	            = true
level_line.element_params           = {"ADI_LINE_GROUP"}
level_line.controllers              = {{"opacity_using_parameter",0},}
level_line.use_mipfilter            = true
level_line.additive_alpha           = true
level_line.h_clip_relation          = h_clip_relations.COMPARE
level_line.level                    = HUD_DEFAULT_NOCLIP_LEVEL
level_line.parent_element	        = "HUD_ADI_mov"
Add(level_line)

local left_0_line_sign             = CreateElement "ceStringPoly"
left_0_line_sign.material          = "hud_font_base"
left_0_line_sign.init_pos          = {0.74, 0}
left_0_line_sign.alignment         = "LeftCenter"
left_0_line_sign.stringdefs        = {0.9*0.010,0.9 * 0.010, 0, 0}
left_0_line_sign.formats           = {"0","%s"}
left_0_line_sign.element_params    = {"ADI_LINE_GROUP","ADI_LINE_GROUP"}
left_0_line_sign.controllers       = {{"text_using_parameter",0},{"opacity_using_parameter",1},}
left_0_line_sign.collimated        = true
left_0_line_sign.use_mipfilter     = true
left_0_line_sign.additive_alpha    = true
left_0_line_sign.isvisible		   = true
left_0_line_sign.h_clip_relation   = h_clip_relations.COMPARE
left_0_line_sign.level			   = HUD_DEFAULT_NOCLIP_LEVEL
left_0_line_sign.parent_element    = "HUD_ADI_mov"
Add(left_0_line_sign)

local right_0_line_sign             = CreateElement "ceStringPoly"
right_0_line_sign.material          = "hud_font_base"
right_0_line_sign.init_pos          = {-0.73, 0}
right_0_line_sign.alignment         = "RightCenter"
right_0_line_sign.stringdefs        = {0.9*0.010,0.9 * 0.010, 0, 0}
right_0_line_sign.formats           = {"0","%s"}
right_0_line_sign.element_params    = {"ADI_LINE_GROUP","ADI_LINE_GROUP"}
right_0_line_sign.controllers       = {{"text_using_parameter",0},{"opacity_using_parameter",1},}
right_0_line_sign.collimated        = true
right_0_line_sign.use_mipfilter     = true
right_0_line_sign.additive_alpha    = true
right_0_line_sign.isvisible		   = true
right_0_line_sign.h_clip_relation   = h_clip_relations.COMPARE
right_0_line_sign.level			   = HUD_DEFAULT_NOCLIP_LEVEL
right_0_line_sign.parent_element    = "HUD_ADI_mov"
Add(right_0_line_sign)

local i
local sign_number
local vertical_distance

for i = 1,18 do
    sign_number = i * 5
    vertical_distance = i * 0.8
    local level_line 				    = CreateElement "ceTexPoly"
    level_line.vertices                 = hud_vert_gen(2000,130)
    level_line.indices                  = {0,1,2,2,3,0}
    level_line.tex_coords               = tex_coord_gen(560,120,935,65,2000,2000)
    level_line.material                 = basic_HUD_material
    level_line.name 			        = create_guid_string()
    level_line.init_pos                 = {0, vertical_distance, 0}
    level_line.init_rot		            = {0, 0, 30}
    level_line.collimated	            = true
    level_line.element_params           = {"ADI_LINE_GROUP"}
    level_line.controllers              = {{"opacity_using_parameter",0},}
    level_line.use_mipfilter            = true
    level_line.additive_alpha           = true
    level_line.h_clip_relation          = h_clip_relations.COMPARE
    level_line.level                    = HUD_DEFAULT_NOCLIP_LEVEL
    level_line.parent_element	        = "HUD_ADI_mov"
    Add(level_line)

    local left_sign             = CreateElement "ceStringPoly"
    left_sign.material          = "hud_font_base"
    left_sign.init_pos          = {0.5, vertical_distance}
    left_sign.alignment         = "LeftCenter"
    left_sign.stringdefs        = {0.9*0.010,0.9 * 0.010, 0, 0}
    left_sign.formats           = {tostring(sign_number),"%s"}
    left_sign.element_params    = {"ADI_LINE_GROUP","ADI_LINE_GROUP"}
    left_sign.controllers       = {{"text_using_parameter",0},{"opacity_using_parameter",1},}
    left_sign.collimated        = true
    left_sign.use_mipfilter     = true
    left_sign.additive_alpha    = true
    left_sign.isvisible		   = true
    left_sign.h_clip_relation   = h_clip_relations.COMPARE
    left_sign.level			   = HUD_DEFAULT_NOCLIP_LEVEL
    left_sign.parent_element    = "HUD_ADI_mov"
    Add(left_sign)

    local right_sign             = CreateElement "ceStringPoly"
    right_sign.material          = "hud_font_base"
    right_sign.init_pos          = {-0.5, vertical_distance}
    right_sign.alignment         = "RightCenter"
    right_sign.stringdefs        = {0.9 * 0.010,0.9 * 0.010, 0, 0}
    right_sign.formats           = {tostring(sign_number),"%s"}
    right_sign.element_params    = {"ADI_LINE_GROUP","ADI_LINE_GROUP"}
    right_sign.controllers       = {{"text_using_parameter",0},{"opacity_using_parameter",1},}
    right_sign.collimated        = true
    right_sign.use_mipfilter     = true
    right_sign.additive_alpha    = true
    right_sign.isvisible		   = true
    right_sign.h_clip_relation   = h_clip_relations.COMPARE
    right_sign.level			   = HUD_DEFAULT_NOCLIP_LEVEL
    right_sign.parent_element    = "HUD_ADI_mov"
    Add(right_sign)
end

for i = 1,18 do
    sign_number = - i * 5
    vertical_distance = - i * 0.8
    local level_line 				    = CreateElement "ceTexPoly"
    level_line.vertices                 = hud_vert_gen(2000,130)
    level_line.indices                  = {0,1,2,2,3,0}
    level_line.tex_coords               = tex_coord_gen(560,245,935,65,2000,2000)
    level_line.material                 = basic_HUD_material
    level_line.name 			        = create_guid_string()
    level_line.init_pos                 = {0, vertical_distance, 0}
    level_line.init_rot		            = {0, 0, 30}
    level_line.collimated	            = true
    level_line.element_params           = {"ADI_LINE_GROUP"}
    level_line.controllers              = {{"opacity_using_parameter",0},}
    level_line.use_mipfilter            = true
    level_line.additive_alpha           = true
    level_line.h_clip_relation          = h_clip_relations.COMPARE
    level_line.level                    = HUD_DEFAULT_NOCLIP_LEVEL
    level_line.parent_element	        = "HUD_ADI_mov"
    Add(level_line)

    local left_sign             = CreateElement "ceStringPoly"
    left_sign.material          = "hud_font_base"
    left_sign.init_pos          = {0.5, vertical_distance}
    left_sign.alignment         = "LeftCenter"
    left_sign.stringdefs        = {0.9*0.010,0.9 * 0.010, 0, 0}
    left_sign.formats           = {tostring(sign_number),"%s"}
    left_sign.element_params    = {"ADI_LINE_GROUP","ADI_LINE_GROUP"}
    left_sign.controllers       = {{"text_using_parameter",0},{"opacity_using_parameter",1},}
    left_sign.collimated        = true
    left_sign.use_mipfilter     = true
    left_sign.additive_alpha    = true
    left_sign.isvisible		   = true
    left_sign.h_clip_relation   = h_clip_relations.COMPARE
    left_sign.level			   = HUD_DEFAULT_NOCLIP_LEVEL
    left_sign.parent_element    = "HUD_ADI_mov"
    Add(left_sign)

    local right_sign             = CreateElement "ceStringPoly"
    right_sign.material          = "hud_font_base"
    right_sign.init_pos          = {-0.5, vertical_distance}
    right_sign.alignment         = "RightCenter"
    right_sign.stringdefs        = {0.9 * 0.010,0.9 * 0.010, 0, 0}
    right_sign.formats           = {tostring(sign_number),"%s"}
    right_sign.element_params    = {"ADI_LINE_GROUP","ADI_LINE_GROUP"}
    right_sign.controllers       = {{"text_using_parameter",0},{"opacity_using_parameter",1},}
    right_sign.collimated        = true
    right_sign.use_mipfilter     = true
    right_sign.additive_alpha    = true
    right_sign.isvisible		   = true
    right_sign.h_clip_relation   = h_clip_relations.COMPARE
    right_sign.level			   = HUD_DEFAULT_NOCLIP_LEVEL
    right_sign.parent_element    = "HUD_ADI_mov"
    Add(right_sign)
end

-- ======================================================================
-- CCRP / TRAM TARGET CUE
-- A-10 style wagon wheel / target designation marker.
--
-- This is the ONLY CCRP target cue block in this file.
-- Do not add a second HUD_CCRP_TARGET_CUE block below this.
--
-- Driven by targeting computer params:
--   HUD_CCRP_TARGET_VALID : 0 hidden, 1 visible
--   HUD_CCRP_TARGET_X     : left/right HUD offset
--   HUD_CCRP_TARGET_Y     : up/down HUD offset
-- ======================================================================

local HUD_CCRP_TARGET_CUE = CreateElement "ceSimple"
HUD_CCRP_TARGET_CUE.name = "HUD_CCRP_TARGET_CUE"
HUD_CCRP_TARGET_CUE.init_pos = {0, 0, default_hud_z_offset}
HUD_CCRP_TARGET_CUE.element_params = {
    "HUD_CCRP_TARGET_VALID",
    "HUD_CCRP_TARGET_X",
    "HUD_CCRP_TARGET_Y"
}
HUD_CCRP_TARGET_CUE.controllers = {
    {"opacity_using_parameter", 0},
    {"move_left_right_using_parameter", 1, 1.0},
    {"move_up_down_using_parameter", 2, 1.0},
}
HUD_CCRP_TARGET_CUE.collimated = true
HUD_CCRP_TARGET_CUE.use_mipfilter = true
HUD_CCRP_TARGET_CUE.additive_alpha = true
HUD_CCRP_TARGET_CUE.h_clip_relation = h_clip_relations.COMPARE
HUD_CCRP_TARGET_CUE.level = HUD_DEFAULT_NOCLIP_LEVEL
HUD_CCRP_TARGET_CUE.parent_element = "hud_base_clip"
HUD_CCRP_TARGET_CUE.isvisible = true
Add(HUD_CCRP_TARGET_CUE)

local function add_ccrp_text(name, value, x, y, size)
    local txt = CreateElement "ceStringPoly"
    txt.name = name
    txt.material = "hud_font_base"
    txt.value = value
    txt.alignment = "CenterCenter"
    txt.stringdefs = {size, size, 0, 0}
    txt.init_pos = {x, y, 0}
    txt.collimated = true
    txt.use_mipfilter = true
    txt.additive_alpha = true
    txt.h_clip_relation = h_clip_relations.COMPARE
    txt.level = HUD_DEFAULT_NOCLIP_LEVEL
    txt.parent_element = "HUD_CCRP_TARGET_CUE"
    txt.isvisible = true
    Add(txt)
end

-- Wagon wheel sized for HUD use.
-- This uses font glyphs because ceTexPoly bars were not rendering reliably in this HUD.
add_ccrp_text("HUD_CCRP_RING_OUTER", "+", 0.0, 0.0, 0.018)
add_ccrp_text("HUD_CCRP_RING_BIG",   "O", 0.0, 0.0, 0.026)
add_ccrp_text("HUD_CCRP_RING_SMALL", "o", 0.0, 0.0, 0.013)

-- Cardinal ticks / spokes
add_ccrp_text("HUD_CCRP_TOP_TICK",    "|",  0.0,   0.034, 0.012)
add_ccrp_text("HUD_CCRP_BOTTOM_TICK", "|",  0.0,  -0.034, 0.012)
add_ccrp_text("HUD_CCRP_LEFT_TICK",   "-", -0.034,  0.0,   0.012)
add_ccrp_text("HUD_CCRP_RIGHT_TICK",  "-",  0.034,  0.0,   0.012)

-- Status label follows the cue. Remove this later if you want only the symbol.
add_ccrp_text("HUD_CCRP_LABEL", "TGT", 0.0, -0.055, 0.009)

