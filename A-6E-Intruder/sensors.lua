-- A-6E Intruder optic sensor declarations
-- declare_sensor() registers sensors in DCS's global database at load time.
-- Names here must match exactly in A-6E.lua Sensors.OPTIC.

local SENSOR_OPTICAL  = 0
local OPTIC_SENSOR_IR = 2

-- Internal AN/AAS-33 TRAM turret
A6E_TRAM_FLIR = {
    category = SENSOR_OPTICAL,
    Name     = "A6E_TRAM_FLIR",
    type     = OPTIC_SENSOR_IR,
    scan_volume = {
        azimuth   = { -45.0, 45.0 },
        elevation = { -90.0, 15.0 },
    },
    view_volume_max = {
        azimuth_sector   = 20.0,   -- 20 deg full FOV (wide)
        elevation_sector = 20.0,
    },
    magnifications  = { 1, 5 },
    resolution      = 0.1,
    laserRanger     = true,
    laserDesignator = true,
}

-- AN/AAQ-28 Litening II targeting pod
A6E_LITENING_FLIR = {
    category = SENSOR_OPTICAL,
    Name     = "A6E_LITENING_FLIR",
    type     = OPTIC_SENSOR_IR,
    scan_volume = {
        azimuth   = { -180.0, 180.0 },
        elevation = { -90.0,   15.0 },
    },
    view_volume_max = {
        azimuth_sector   = 40.0,   -- 40 deg full FOV at widest zoom
        elevation_sector = 40.0,
    },
    magnifications  = { 1, 2, 4, 8, 17 },
    resolution      = 0.07,
    laserRanger     = true,
    laserDesignator = true,
}

declare_sensor(A6E_TRAM_FLIR)
declare_sensor(A6E_LITENING_FLIR)
