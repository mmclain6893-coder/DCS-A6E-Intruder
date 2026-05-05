dofile(LockOn_Options.script_path.."devices.lua")
dofile(LockOn_Options.script_path.."command_defs.lua")

local gettext = require("i_18n")
_ = gettext.translate

local RadioPanel = GetSelf()

local update_time_step = 0.02
make_default_activity(update_time_step)

local sensor_data = get_base_data()

local SWITCH_OFF = 0
local SWITCH_ON = 1
local SWITCH_TEST = -1

switch_count = 0
function _switch_counter()
    switch_count = switch_count + 1
    return switch_count
end

local uhf_mode_switch = _switch_counter()
local uhf_freq_a = _switch_counter()
local uhf_freq_b = _switch_counter()
local uhf_freq_c = _switch_counter()
local uhf_guard = _switch_counter()
local uhf_volume = _switch_counter()

local tacan_mode_switch = _switch_counter()
local tacan_freq_a = _switch_counter()
local tacan_freq_b = _switch_counter()

local tacan_ant_switch = _switch_counter()
local uhf_ant_switch = _switch_counter()

target_status = {
	{uhf_mode_switch , SWITCH_OFF, get_param_handle("PTN_178"), "PTN_178"},
	{uhf_freq_a , SWITCH_OFF, get_param_handle("PTN_179"), "PTN_179"},
	{uhf_freq_b , SWITCH_OFF, get_param_handle("PTN_180"), "PTN_180"},
	{uhf_freq_c , SWITCH_OFF, get_param_handle("PTN_181"), "PTN_181"},
	{uhf_guard , SWITCH_OFF, get_param_handle("PTN_182"), "PTN_182"},
    {uhf_volume , SWITCH_OFF, get_param_handle("PTN_183"), "PTN_183"},
    {tacan_mode_switch , SWITCH_ON, get_param_handle("PTN_184"), "PTN_184"},
    {tacan_freq_a , SWITCH_OFF, get_param_handle("PTN_185"), "PTN_185"},
    {tacan_freq_b , SWITCH_OFF, get_param_handle("PTN_186"), "PTN_186"},
    {tacan_ant_switch, SWITCH_OFF, get_param_handle("PTN_235"), "PTN_235"},
    {uhf_ant_switch, SWITCH_OFF, get_param_handle("PTN_236"), "PTN_236"},
}

current_status = {
	{uhf_mode_switch , SWITCH_OFF,},
	{uhf_freq_a , SWITCH_OFF,},
	{uhf_freq_b , SWITCH_OFF,},
	{uhf_freq_c , SWITCH_OFF,},
	{uhf_guard , SWITCH_OFF,},
    {uhf_volume , SWITCH_OFF,},
    {tacan_mode_switch , SWITCH_OFF,},
    {tacan_freq_a , SWITCH_OFF, },
    {tacan_freq_b , SWITCH_OFF, },
    {tacan_ant_switch, SWITCH_OFF,},
    {uhf_ant_switch, SWITCH_OFF,},
}

local UHF_channel_display = get_param_handle("UHF_DISPLAY")
local TACAN_A1_Display = get_param_handle("PTN_187")
local TACAN_A2_Display = get_param_handle("PTN_188")
local TACAN_B_Display = get_param_handle("PTN_189")
local TACAN_CHANN_SEL = get_param_handle("tacan_chann")
local TACAN_MODE_SEL = get_param_handle("tacan_mode")

function post_initialize()
end

TACAN_CHAN_A1 = 0
TACAN_CHAN_A2 = 0
TACAN_CHAN_B = 0

UHF_FREQ_TEN = 25
UHF_FREQ_ONE = 6
UHF_FREQ_DIG = 00
UHF_LAST = 0

-- Commands
RadioPanel:listen_command(Keys.UHFMode)
RadioPanel:listen_command(Keys.UHFVolume)
RadioPanel:listen_command(Keys.UHFGuard)
RadioPanel:listen_command(Keys.UHFFreqAUP)
RadioPanel:listen_command(Keys.UHFFreqADOWN)
RadioPanel:listen_command(Keys.UHFFreqBUP)
RadioPanel:listen_command(Keys.UHFFreqBDOWN)
RadioPanel:listen_command(Keys.UHFFreqCUP)
RadioPanel:listen_command(Keys.UHFFreqCDOWN)
RadioPanel:listen_command(Keys.UHFFreqASTOP)
RadioPanel:listen_command(Keys.UHFFreqBSTOP)
RadioPanel:listen_command(Keys.UHFFreqCSTOP)

RadioPanel:listen_command(Keys.TACANMode)
RadioPanel:listen_command(Keys.TACANChanA)
RadioPanel:listen_command(Keys.TACANChanB)

RadioPanel:listen_command(Keys.TACANAntUP)
RadioPanel:listen_command(Keys.TACANAntDOWN)
RadioPanel:listen_command(Keys.UHFAntUP)
RadioPanel:listen_command(Keys.UHFAntDOWN)

function SetCommand(command,value)
	if command == Keys.UHFMode then
		if value > 0.5 then
			target_status[uhf_mode_switch][2] = target_status[uhf_mode_switch][2] + 0.5
			if target_status[uhf_mode_switch][2] > 1 then target_status[uhf_mode_switch][2] = 1 end
		else
			target_status[uhf_mode_switch][2] = target_status[uhf_mode_switch][2] - 0.5
			if target_status[uhf_mode_switch][2] < 0 then target_status[uhf_mode_switch][2] = 0 end
		end
	elseif command == Keys.UHFGuard then
		target_status[uhf_guard][2] = 1 - target_status[uhf_guard][2]
		if target_status[uhf_guard][2] == SWITCH_ON then UHF_LAST = 5 else UHF_LAST = 0 end
	elseif command == Keys.UHFVolume then
		if value > 0.5 then
			target_status[uhf_volume][2] = target_status[uhf_volume][2] + 0.05
			if target_status[uhf_volume][2] > 1 then target_status[uhf_volume][2] = 1 end
		else
			target_status[uhf_volume][2] = target_status[uhf_volume][2] - 0.05
			if target_status[uhf_volume][2] < 0 then target_status[uhf_volume][2] = 0 end
		end
	elseif command == Keys.UHFFreqAUP then target_status[uhf_freq_a][2] = SWITCH_ON
	elseif command == Keys.UHFFreqADOWN then target_status[uhf_freq_a][2] = SWITCH_TEST
	elseif command == Keys.UHFFreqASTOP then target_status[uhf_freq_a][2] = SWITCH_OFF
	elseif command == Keys.UHFFreqBUP then target_status[uhf_freq_b][2] = SWITCH_ON
	elseif command == Keys.UHFFreqBDOWN then target_status[uhf_freq_b][2] = SWITCH_TEST
	elseif command == Keys.UHFFreqBSTOP then target_status[uhf_freq_b][2] = SWITCH_OFF
	elseif command == Keys.UHFFreqCUP then target_status[uhf_freq_c][2] = SWITCH_ON
	elseif command == Keys.UHFFreqCDOWN then target_status[uhf_freq_c][2] = SWITCH_TEST
	elseif command == Keys.UHFFreqCSTOP then target_status[uhf_freq_c][2] = SWITCH_OFF
    -- TACAN
    elseif command == Keys.TACANMode then
		if value > 0.5 then
			target_status[tacan_mode_switch][2] = target_status[tacan_mode_switch][2] + 0.5
			if target_status[tacan_mode_switch][2] > 1 then target_status[tacan_mode_switch][2] = 1 end
		else
			target_status[tacan_mode_switch][2] = target_status[tacan_mode_switch][2] - 0.5
			if target_status[tacan_mode_switch][2] < 0 then target_status[tacan_mode_switch][2] = 0 end
        end
        TACAN_MODE_SEL:set(target_status[tacan_mode_switch][2] * 2)
    elseif command == Keys.TACANChanA then
		if value > 0.5 then
			target_status[tacan_freq_a][2] = target_status[tacan_freq_a][2] + 0.0833
			if target_status[tacan_freq_a][2] > 1 then target_status[tacan_freq_a][2] = 1 end
		else
			target_status[tacan_freq_a][2] = target_status[tacan_freq_a][2] - 0.0833
			if target_status[tacan_freq_a][2] < 0 then target_status[tacan_freq_a][2] = 0 end
        end
    elseif command == Keys.TACANChanB then
		if value > 0.5 then
			target_status[tacan_freq_b][2] = target_status[tacan_freq_b][2] + 0.1
			if target_status[tacan_freq_b][2] > 1 then target_status[tacan_freq_b][2] = 1 end
		else
			target_status[tacan_freq_b][2] = target_status[tacan_freq_b][2] - 0.1
			if target_status[tacan_freq_b][2] < 0 then target_status[tacan_freq_b][2] = 0 end
        end
    elseif command == Keys.TACANAntUP then
        if target_status[tacan_ant_switch][2] < 0.5 then target_status[tacan_ant_switch][2] = target_status[tacan_ant_switch][2] + 1 end
    elseif command == Keys.TACANAntDOWN then
        if target_status[tacan_ant_switch][2] > -0.5 then target_status[tacan_ant_switch][2] = target_status[tacan_ant_switch][2] - 1 end
    elseif command == Keys.UHFAntUP then
        if target_status[uhf_ant_switch][2] < 0.5 then target_status[uhf_ant_switch][2] = target_status[uhf_ant_switch][2] + 1 end
    elseif command == Keys.UHFAntDOWN then
        if target_status[uhf_ant_switch][2] > -0.5 then target_status[uhf_ant_switch][2] = target_status[uhf_ant_switch][2] - 1 end
	end
end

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

function update_UHF_channel()
	-- UHF logic (kept from your original)
end

function update()
	update_switch_status()
    -- Add UHF / TACAN display updates here if needed
end

need_to_be_closed = false