dofile(LockOn_Options.script_path.."VDI/vdi_def.lua")

SHOW_MASKS = true

-- Base clip
VDI_base_clip 			 	    = CreateElement "ceMeshPoly"
VDI_base_clip.name 			    = "vdi_base_clip"
VDI_base_clip.primitivetype   	= "triangles"
if not aspect then aspect = 1.0 end
VDI_base_clip.vertices 		    = { {1, aspect}, {1,-aspect}, {-1,-aspect}, {-1,aspect} }
VDI_base_clip.indices 		    = {0,1,2,0,2,3}
VDI_base_clip.init_pos		    = {0, 0, 0}
VDI_base_clip.material		    = "DBG_BLACK"
VDI_base_clip.h_clip_relation   = h_clip_relations.REWRITE_LEVEL
VDI_base_clip.level			    = VDI_DEFAULT_NOCLIP_LEVEL
VDI_base_clip.isdraw		    = true
VDI_base_clip.element_params    = {"VDI_DIS_ENABLE"}
VDI_base_clip.controllers       = {{"opacity_using_parameter",0}}
VDI_base_clip.isvisible		    = true
Add(VDI_base_clip)

-- Analog test overlay
local vdi_analog_test 				   = CreateElement "ceTexPoly"
vdi_analog_test.vertices                 = vdi_vert_gen(4200 ,3200)
vdi_analog_test.indices                  = {0,1,2,2,3,0}
vdi_analog_test.tex_coords               = tex_coord_gen(1055,850,900,765,2048,2048)
vdi_analog_test.material                 = basic_vdi_material_BR
vdi_analog_test.name 			           = create_guid_string()
vdi_analog_test.init_pos                 = {0, 0, 0}
vdi_analog_test.collimated	           = true
vdi_analog_test.element_params           = {"VDI_ANALOG_TEST_ENABLE"}
vdi_analog_test.controllers              = {{"opacity_using_parameter",0}}
vdi_analog_test.use_mipfilter            = true
vdi_analog_test.additive_alpha           = true
vdi_analog_test.h_clip_relation          = h_clip_relations.COMPARE
vdi_analog_test.level                    = VDI_DEFAULT_NOCLIP_LEVEL
vdi_analog_test.parent_element	        = "vdi_base_clip"
Add(vdi_analog_test)

-- TC test overlay
local vdi_tc_test_overlay 				   = CreateElement "ceTexPoly"
vdi_tc_test_overlay.vertices                 = vdi_vert_gen(4200 ,3200)
vdi_tc_test_overlay.indices                  = {0,1,2,2,3,0}
vdi_tc_test_overlay.tex_coords               = tex_coord_gen(1055,25,840,735,2048,2048)
vdi_tc_test_overlay.material                 = basic_vdi_material_BR
vdi_tc_test_overlay.name 			         = create_guid_string()
vdi_tc_test_overlay.init_pos                 = {0, 0, 0}
vdi_tc_test_overlay.collimated	           = true
vdi_tc_test_overlay.element_params           = {"VDI_TC_TEST_ENABLE"}
vdi_tc_test_overlay.controllers              = {{"opacity_using_parameter",0}}
vdi_tc_test_overlay.use_mipfilter            = true
vdi_tc_test_overlay.additive_alpha           = true
vdi_tc_test_overlay.h_clip_relation          = h_clip_relations.COMPARE
vdi_tc_test_overlay.level                    = VDI_DEFAULT_NOCLIP_LEVEL
vdi_tc_test_overlay.parent_element	        = "vdi_base_clip"
Add(vdi_tc_test_overlay)

-- Always visible bank indicator
local vdi_bank_ind_r				     = CreateElement "ceTexPoly"
vdi_bank_ind_r.vertices                 = vdi_vert_gen(700 ,60)
vdi_bank_ind_r.indices                  = {0,1,2,2,3,0}
vdi_bank_ind_r.tex_coords               = tex_coord_gen(465,90,180,20,2048,2048)
vdi_bank_ind_r.material                 = basic_vdi_material_BR
vdi_bank_ind_r.name 			         = create_guid_string()
vdi_bank_ind_r.init_pos                 = {1700/2000 , 0, 0}
vdi_bank_ind_r.collimated	             = true
vdi_bank_ind_r.use_mipfilter            = true
vdi_bank_ind_r.additive_alpha           = true
vdi_bank_ind_r.element_params         = {"VDI_SIM_DIS_ENABLE", "VDI_TRIM_MOVE_PARAM"}
vdi_bank_ind_r.controllers            = {{"opacity_using_parameter",0},{"move_up_down_using_parameter",1, 0.1}}
vdi_bank_ind_r.h_clip_relation          = h_clip_relations.COMPARE
vdi_bank_ind_r.level                    = VDI_DEFAULT_NOCLIP_LEVEL
vdi_bank_ind_r.parent_element           = "vdi_base_clip"
Add(vdi_bank_ind_r)

local vdi_bank_ind_l				     = CreateElement "ceTexPoly"
vdi_bank_ind_l.vertices                 = vdi_vert_gen(700 ,60)
vdi_bank_ind_l.indices                  = {0,1,2,2,3,0}
vdi_bank_ind_l.tex_coords               = tex_coord_gen(465,90,180,20,2048,2048)
vdi_bank_ind_l.material                 = basic_vdi_material_BR
vdi_bank_ind_l.name 			         = create_guid_string()
vdi_bank_ind_l.init_pos                 = {-1700/2000 , 0, 0}
vdi_bank_ind_l.collimated	             = true
vdi_bank_ind_l.use_mipfilter            = true
vdi_bank_ind_l.additive_alpha           = true
vdi_bank_ind_l.element_params         = {"VDI_SIM_DIS_ENABLE", "VDI_TRIM_MOVE_PARAM"}
vdi_bank_ind_l.controllers            = {{"opacity_using_parameter",0},{"move_up_down_using_parameter",1, 0.1}}
vdi_bank_ind_l.h_clip_relation          = h_clip_relations.COMPARE
vdi_bank_ind_l.level                    = VDI_DEFAULT_NOCLIP_LEVEL
vdi_bank_ind_l.parent_element           = "vdi_base_clip"
Add(vdi_bank_ind_l)

-- Bank rotation
local VDI_ADI_rot                   = CreateElement "ceSimple"
VDI_ADI_rot.name                    = "VDI_SIM_BANK_rot"
VDI_ADI_rot.init_pos                = {0, 0, 0}
VDI_ADI_rot.element_params          = {"VDI_BANK"}
VDI_ADI_rot.controllers             = {{"rotate_using_parameter",0,1}}
VDI_ADI_rot.collimated	            = true
VDI_ADI_rot.use_mipfilter           = true
VDI_ADI_rot.additive_alpha          = true
VDI_ADI_rot.h_clip_relation         = h_clip_relations.COMPARE
VDI_ADI_rot.level                   = VDI_DEFAULT_NOCLIP_LEVEL
VDI_ADI_rot.parent_element	        = "vdi_base_clip"
Add(VDI_ADI_rot)

-- Bank line
local vdi_bank_line				     = CreateElement "ceTexPoly"
vdi_bank_line.vertices                 = vdi_vert_gen(60 , 500)
vdi_bank_line.indices                  = {0,1,2,2,3,0}
vdi_bank_line.tex_coords               = tex_coord_gen(465,90,180,20,2048,2048)
vdi_bank_line.material                 = basic_vdi_material_BR
vdi_bank_line.name 			         = create_guid_string()
vdi_bank_line.init_pos                 = {0, 1300/1500, 0}
vdi_bank_line.collimated	             = true
vdi_bank_line.use_mipfilter            = true
vdi_bank_line.additive_alpha           = true
vdi_bank_line.element_params         = {"VDI_SIM_DIS_ENABLE", "VDI_BANK_MOVE_PARAM"}
vdi_bank_line.controllers            = {{"opacity_using_parameter",0},{"move_up_down_using_parameter",1, 0.1}}
vdi_bank_line.h_clip_relation          = h_clip_relations.COMPARE
vdi_bank_line.level                    = VDI_DEFAULT_NOCLIP_LEVEL
vdi_bank_line.parent_element           = "VDI_SIM_BANK_rot"
Add(vdi_bank_line)

-- Impact symbol
local vdi_impact_sym				     = CreateElement "ceTexPoly"
vdi_impact_sym.vertices                 = vdi_vert_gen(130 , 130)
vdi_impact_sym.indices                  = {0,1,2,2,3,0}
vdi_impact_sym.tex_coords               = tex_coord_gen(110, 580, 80, 80,2048,2048)
vdi_impact_sym.material                 = basic_vdi_material_BR
vdi_impact_sym.name 			         = create_guid_string()
vdi_impact_sym.init_pos                 = {0, 0, 0}
vdi_impact_sym.collimated	             = true
vdi_impact_sym.use_mipfilter            = true
vdi_impact_sym.additive_alpha           = true
vdi_impact_sym.element_params         = {"VDI_SIM_DIS_ENABLE", "VDI_PITCH_MOVE", "VDI_YAW_MOVE"}
vdi_impact_sym.controllers            = {{"opacity_using_parameter",0},{"move_up_down_using_parameter",1, 0.1}, {"move_left_right_using_parameter",2, 0.1}}
vdi_impact_sym.h_clip_relation          = h_clip_relations.COMPARE
vdi_impact_sym.level                    = VDI_DEFAULT_NOCLIP_LEVEL
vdi_impact_sym.parent_element           = "vdi_base_clip"
Add(vdi_impact_sym)

-- Load analog page
dofile(LockOn_Options.script_path.."VDI/vdi_analog_page.lua")

-- Load TRAM CCRP symbology page
dofile(LockOn_Options.script_path.."VDI/vdi_tram_page.lua")

-- Load TRAM VDI ground-radar symbology page
dofile(LockOn_Options.script_path.."VDI/vdi_radar_page.lua")

need_to_be_closed = false
