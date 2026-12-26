-- ===========================================================================
-- config.lua - every tunable constant of the driving game.
-- Shared constants only: no mutable game state lives here.
-- Imported first by scripts/main.lua so later modules can compute with them.
-- ===========================================================================

-- Look / shaders -----------------------------------------------------------
SHADER_COUNT = 3
SHADER_BLOOM = 0.26

-- Skid marks ---------------------------------------------------------------
SKID_BASE = 140
SKID_SLOTS = 32

-- Highway (LOD0) segments --------------------------------------------------
ROAD_Z_STEP = 3.9
ROAD_BASE = 220
ROAD_SLOTS = 25
ROAD_BEHIND = 12

-- Highway LOD1 (near far-road) --------------------------------------------
ROAD_LOD1_BEHIND = 4
ROAD_LOD1_AHEAD = 4
ROAD_LOD1_SLOTS = ROAD_LOD1_BEHIND + ROAD_LOD1_AHEAD
ROAD_LOD1_BASE = 125
ROAD_LOD1_STEP = 15.6
ROAD_LOD1_LEN = 18.0
ROAD_LOD1_START_OFF = 3
ROAD_LOD1_BEHIND_OFF = 3

-- Highway LOD2 -------------------------------------------------------------
ROAD_LOD2_BEHIND = 4
ROAD_LOD2_AHEAD = 4
ROAD_LOD2_SLOTS = ROAD_LOD2_BEHIND + ROAD_LOD2_AHEAD
ROAD_LOD2_BASE = 200
ROAD_LOD2_STEP = 56.0
ROAD_LOD2_LEN = 64.0
ROAD_LOD2_START_OFF = 2
ROAD_LOD2_BEHIND_OFF = 2

-- Highway LOD3 (furthest) --------------------------------------------------
ROAD_LOD3_BEHIND = 4
ROAD_LOD3_AHEAD = 4
ROAD_LOD3_SLOTS = ROAD_LOD3_BEHIND + ROAD_LOD3_AHEAD
ROAD_LOD3_BASE = 210
ROAD_LOD3_STEP = 148.0
ROAD_LOD3_LEN = 160.0
ROAD_LOD3_START_OFF = 2
ROAD_LOD3_BEHIND_OFF = 2

-- Far neighborhood proxies -------------------------------------------------
FAR_NEIGHS_BEHIND = 2
FAR_NEIGHS_AHEAD = 3
FAR_NEIGHS = FAR_NEIGHS_BEHIND + FAR_NEIGHS_AHEAD
FAR_NEIGH_SLOT_BASE = 21

-- Highway cross-section ----------------------------------------------------
ROAD_SURFACE_OFFSET = 0.58
HIGHWAY_MODEL_WIDTH = 18.0
HIGHWAY_HALF_WIDTH = 7.2
HIGHWAY_TAPER_WIDTH = 8.4
HIGHWAY_BLEND_WIDTH = 8.4
HIGHWAY_SPAWN_LANE = 3.5

-- Neighborhoods ------------------------------------------------------------
NEIGH_SPACING = 135.0
NEIGH_FIRST_Z = 60.0
ACTIVE_NEIGHS = 2
NEIGH_ROAD_SEGS = 28
NEIGH_HOUSES = 12
NEIGH_MALLS = 1
NEIGH_ENTITIES = NEIGH_ROAD_SEGS + NEIGH_HOUSES + NEIGH_MALLS
NEIGH_SLOT_BASE = 32

-- Side (neighborhood) road cross-section -----------------------------------
SIDE_ROAD_WIDTH = 8.6
SIDE_ROAD_SEG_LEN = 11.4
SIDE_ROAD_HALF = 4.3
SIDE_ROAD_TAPER = 5.3

-- Spur path starts past the highway mesh edge so the first segment's near face
-- lands flush (segments are longer than path spacing and overhang both ends).
-- Overlap buries the straight stem face past the curved highway edge (chord vs arc).
NEIGH_SPUR_LEN = 94.0
NEIGH_SPUR_PTS = 13
NEIGH_SPUR_STEP = NEIGH_SPUR_LEN / (NEIGH_SPUR_PTS - 1)
NEIGH_JOIN_OVERLAP = 0.55
NEIGH_JOIN_DIST = HIGHWAY_MODEL_WIDTH * 0.5 - NEIGH_JOIN_OVERLAP + (SIDE_ROAD_SEG_LEN - NEIGH_SPUR_STEP) * 0.5

-- Highway gas stations -----------------------------------------------------
GAS_SPACING = 270.0
GAS_FIRST_Z = 127.5
ACTIVE_GAS = 3
GAS_SLOT_BASE = 122
GAS_HALF_W = 14.0
GAS_HALF_D = 11.0
GAS_DECK_TAPER = 1.6
GAS_JOIN_OVERLAP = 0.55
GAS_JOIN_DIST = HIGHWAY_MODEL_WIDTH * 0.5 - GAS_JOIN_OVERLAP + GAS_HALF_D

-- Fuel ---------------------------------------------------------------------
FUEL_BURN_BASE = 0.55
FUEL_BURN_BOOST = 0.95
FUEL_REFILL_RATE = 35.0
FUEL_LIMP_MPH = 22.0

-- Car body and collision ---------------------------------------------------
CAR_RIDE_CLEARANCE = 0.22
CAR_COL_RADIUS = 1.02
CAR_BODY_HALF_H = 0.53
ROAD_BODY_HALF_H = 0.575
CRASH_SOUND_SLOT = 9
CRASH_SPEED_MPH = 45.0
ROAD_EMBANKMENT_MAX_STEP = 0.72

-- Units and drivetrain -----------------------------------------------------
MPS_TO_MPH = 2.236936
MPH_TO_MPS = 0.44704
MAX_SPEED_MPH = 104.0
MAX_SPEED_MPS = MAX_SPEED_MPH * MPH_TO_MPS
GEAR_MAX_MPH = { 22.0, 40.0, 58.0, 76.0, 92.0, 104.0 }
GEAR_DOWN_MPH = { 0.0, 17.0, 34.0, 51.0, 68.0, 84.0 }
GEAR_ACCEL = { 6.2, 4.6, 3.6, 3.1, 2.85, 2.75 }

-- Wheels (separate attached entities) --------------------------------------
WHEEL_SLOT_FL = 28
WHEEL_SLOT_FR = 29
WHEEL_SLOT_RL = 30
WHEEL_SLOT_RR = 31
WHEEL_OX = 0.84
WHEEL_OY = 0.11
WHEEL_OZ = 1.32
WHEEL_RADIUS = 0.33
WHEEL_SIZE_X = 0.20
WHEEL_SIZE_Y = 0.66
WHEEL_SIZE_Z = 0.66
WHEEL_STEER_DEG = 34.0

-- Buildings that can be spawned in a neighborhood --------------------------
HOUSE_SPECS = {
{ 3, 9.4, 6.4, 7.6 },
{ 4, 11.2, 8.2, 8.8 },
{ 5, 12.6, 6.8, 9.0 },
{ 4, 11.8, 8.6, 9.2 },
{ 3, 9.8, 6.8, 8.0 },
{ 5, 13.4, 7.2, 9.4 },
{ 4, 10.8, 7.8, 8.6 },
{ 3, 9.2, 6.2, 7.4 },
{ 5, 12.2, 6.6, 8.8 },
{ 4, 12.2, 8.8, 9.4 },
{ 3, 10.0, 6.8, 8.2 },
{ 5, 13.6, 7.4, 9.6 },
{ 4, 11.4, 8.4, 9.0 },
{ 3, 9.6, 6.5, 7.8 },
{ 4, 11.0, 8.0, 8.6 },
{ 5, 12.8, 7.0, 9.2 },
{ 3, 9.0, 6.2, 7.4 },
{ 4, 12.0, 8.8, 9.4 },
{ 5, 13.2, 7.2, 9.4 },
{ 3, 9.8, 6.6, 8.0 },
{ 4, 11.6, 8.4, 9.0 },
{ 5, 12.4, 6.8, 8.8 },
}
