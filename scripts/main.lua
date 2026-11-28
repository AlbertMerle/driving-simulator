api_version(2)
set_mode("mesh")
import_model(0, "models/car.glb")
import_model(1, "models/road_seg.glb")
import_model(2, "models/side_road_seg.glb")
import_model(3, "models/house_cottage.glb")
import_model(4, "models/house_suburban.glb")
import_model(5, "models/house_modern.glb")
import_model(6, "models/shopping_mall.glb")
import_model(7, "models/wheel.glb")
import_model(8, "models/gas_station.glb")
import_model(9, "models/road_seg_lod1.glb")
import_model(10, "models/road_seg_lod2.glb")
import_model(11, "models/neigh_lod.glb")
import_model(12, "models/road_seg_lod3.glb")
import_audio(0, "sounds/engine_1000.wav", "effect")
import_audio(1, "sounds/engine_2000.wav", "effect")
import_audio(2, "sounds/engine_3000.wav", "effect")
import_audio(3, "sounds/engine_4000.wav", "effect")
import_audio(4, "sounds/engine_5000.wav", "effect")
import_audio(5, "sounds/engine_6000.wav", "effect")
import_audio(6, "sounds/shift.wav", "effect")
import_audio(7, "sounds/wind_low.wav", "ambience")
import_audio(8, "sounds/wind_high.wav", "ambience")
import_audio(9, "sounds/car_crash.wav", "effect")
import_audio(10, "sounds/tire_screech.wav", "effect")
import_shader(0, "shaders/sunny_bloom.glsl")
import_shader(1, "shaders/golden_hour.glsl")
import_shader(2, "shaders/cool_cinema.glsl")
SHADER_COUNT = 3
SHADER_BLOOM = 0.26
shader_mode = 0
shader_boost_amt = 0
shader_crash_flash = 0
function update_shader_params()
if shader_mode < 0 then
return
end
local speed_n = math.clamp(car_speed / MAX_SPEED_MPS, 0.0, 1.0)
camera.shader_param(0, speed_n)
camera.shader_param(1, shader_boost_amt)
camera.shader_param(2, shader_crash_flash)
camera.shader_param(3, SHADER_BLOOM)
end
function apply_shader_mode()
camera.shader(shader_mode)
update_shader_params()
end
SKID_BASE = 140
SKID_SLOTS = 60
skid_idx = 0
skid_dist = 0
ROAD_Z_STEP = 3.9
ROAD_SLOTS = 20
ROAD_BEHIND = 4
ROAD_LOD1_BEHIND = 6
ROAD_LOD1_AHEAD = 7
ROAD_LOD1_SLOTS = ROAD_LOD1_BEHIND + ROAD_LOD1_AHEAD
ROAD_LOD1_BASE = 125
ROAD_LOD1_STEP = 15.6
ROAD_LOD1_LEN = 18.0
ROAD_LOD2_BEHIND = 4
ROAD_LOD2_AHEAD = 5
ROAD_LOD2_SLOTS = ROAD_LOD2_BEHIND + ROAD_LOD2_AHEAD
ROAD_LOD2_BASE = 200
ROAD_LOD2_STEP = 56.0
ROAD_LOD2_LEN = 64.0
ROAD_LOD2_START_OFF = 2
ROAD_LOD3_BEHIND = 4
ROAD_LOD3_AHEAD = 5
ROAD_LOD3_SLOTS = ROAD_LOD3_BEHIND + ROAD_LOD3_AHEAD
ROAD_LOD3_BASE = 209
ROAD_LOD3_STEP = 148.0
ROAD_LOD3_LEN = 160.0
ROAD_LOD3_START_OFF = 2
ROAD_LOD2_BEHIND_OFF = 1
ROAD_LOD3_BEHIND_OFF = 1
FAR_NEIGHS_BEHIND = 3
FAR_NEIGHS_AHEAD = 4
FAR_NEIGHS = FAR_NEIGHS_BEHIND + FAR_NEIGHS_AHEAD
FAR_NEIGH_SLOT_BASE = 21
ROAD_SURFACE_OFFSET = 0.58
HIGHWAY_MODEL_WIDTH = 18.0
HIGHWAY_HALF_WIDTH = 7.2
HIGHWAY_TAPER_WIDTH = 8.4
HIGHWAY_BLEND_WIDTH = 8.4
HIGHWAY_SPAWN_LANE = 3.5
NEIGH_SPACING = 135.0
NEIGH_FIRST_Z = 60.0
ACTIVE_NEIGHS = 2
NEIGH_ROAD_SEGS = 28
NEIGH_HOUSES = 16
NEIGH_MALLS = 1
NEIGH_ENTITIES = NEIGH_ROAD_SEGS + NEIGH_HOUSES + NEIGH_MALLS
NEIGH_SLOT_BASE = 32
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
GAS_SPACING = 270.0
GAS_FIRST_Z = 127.5
ACTIVE_GAS = 3
GAS_SLOT_BASE = 122
GAS_HALF_W = 14.0
GAS_HALF_D = 11.0
GAS_DECK_TAPER = 1.6
GAS_JOIN_OVERLAP = 0.55
GAS_JOIN_DIST = HIGHWAY_MODEL_WIDTH * 0.5 - GAS_JOIN_OVERLAP + GAS_HALF_D
FUEL_BURN_BASE = 0.55
FUEL_BURN_BOOST = 0.95
FUEL_REFILL_RATE = 35.0
FUEL_LIMP_MPH = 22.0
car_fuel = 100.0
car_refueling = 0
CAR_RIDE_CLEARANCE = 0.22
CAR_COL_RADIUS = 1.02
CAR_BODY_HALF_H = 0.53
ROAD_BODY_HALF_H = 0.575
car_body = -1
road_bodies = {}
neigh_road_bodies = {}
last_phys_step = 0
CRASH_SOUND_SLOT = 9
CRASH_SPEED_MPH = 45.0
ROAD_EMBANKMENT_MAX_STEP = 0.72
MPS_TO_MPH = 2.236936
MPH_TO_MPS = 0.44704
MAX_SPEED_MPH = 104.0
MAX_SPEED_MPS = MAX_SPEED_MPH * MPH_TO_MPS
GEAR_MAX_MPH = { 22.0, 40.0, 58.0, 76.0, 92.0, 104.0 }
GEAR_DOWN_MPH = { 0.0, 17.0, 34.0, 51.0, 68.0, 84.0 }
GEAR_ACCEL = { 6.2, 4.6, 3.6, 3.1, 2.85, 2.75 }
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
wheel_spin = 0
car_x = 0
car_y = 4
car_z = 0
car_vx = 0
car_vy = 0
car_vz = 0
car_yaw = 0
car_yaw_rate = 0
car_pitch = 0
car_roll = 0
car_pitch_rate = 0
car_roll_rate = 0
car_speed = 0
car_fwd_speed = 0
car_lat_speed = 0
car_gear = 1
car_revs = 0
car_rpm = 1000
shift_timer = 0
car_grounded = 1
car_wheels_grounded = 4
car_on_road = 1
steer_cur = 0
susp_pitch = 0
susp_roll = 0
prev_fwd_vel = 0
last_px = 0
last_pz = 0
road_base_idx = 999999
cam_follow_yaw = 0
cam_pull_accum_yaw = 0
cam_pull_accum_pitch = 0
crash_cooldown = 0
crash_count = 0
last_crash_mph = 0
function spawn_wheels()
entity.spawn(28, car_x, car_y, car_z, WHEEL_SIZE_X, WHEEL_SIZE_Y, WHEEL_SIZE_Z, 1, 1, 1)
entity.model(28, 7)
entity.solid(28, 0)
entity.gravity(28, 0)
entity.shadow(28, 0)
entity.cast_shadow(28, 1)
entity.attach(28, 0, -1, -WHEEL_OX, 0, WHEEL_OZ)
entity.spawn(29, car_x, car_y, car_z, WHEEL_SIZE_X, WHEEL_SIZE_Y, WHEEL_SIZE_Z, 1, 1, 1)
entity.model(29, 7)
entity.solid(29, 0)
entity.gravity(29, 0)
entity.shadow(29, 0)
entity.cast_shadow(29, 1)
entity.attach(29, 0, -1, WHEEL_OX, 0, WHEEL_OZ)
entity.spawn(30, car_x, car_y, car_z, WHEEL_SIZE_X, WHEEL_SIZE_Y, WHEEL_SIZE_Z, 1, 1, 1)
entity.model(30, 7)
entity.solid(30, 0)
entity.gravity(30, 0)
entity.shadow(30, 0)
entity.cast_shadow(30, 1)
entity.attach(30, 0, -1, -WHEEL_OX, 0, -WHEEL_OZ)
entity.spawn(31, car_x, car_y, car_z, WHEEL_SIZE_X, WHEEL_SIZE_Y, WHEEL_SIZE_Z, 1, 1, 1)
entity.model(31, 7)
entity.solid(31, 0)
entity.gravity(31, 0)
entity.shadow(31, 0)
entity.cast_shadow(31, 1)
entity.attach(31, 0, -1, WHEEL_OX, 0, -WHEEL_OZ)
wheel_spin = 0
entity.attach_turn(28, 0, 0, 0)
entity.attach_turn(29, 0, 0, 0)
entity.attach_turn(30, 0, 0, 0)
entity.attach_turn(31, 0, 0, 0)
end
function update_wheel_visuals(dt, fwd_vel)
wheel_spin = wheel_spin + (fwd_vel / WHEEL_RADIUS) * 57.29578 * dt
while wheel_spin > 360 do wheel_spin = wheel_spin - 360 end
while wheel_spin < -360 do wheel_spin = wheel_spin + 360 end
local eff_steer_deg = WHEEL_STEER_DEG / (1.0 + math.abs(fwd_vel) * 0.045)
local steer_ang = steer_cur * eff_steer_deg
local sin_sp = math.sin(wheel_spin)
local cos_sp = math.cos(wheel_spin)
local sin_st = math.sin(steer_ang)
local cos_st = math.cos(steer_ang)
local fdx = WHEEL_RADIUS * sin_sp * sin_st
local fdy = WHEEL_RADIUS * cos_sp
local fdz = WHEEL_RADIUS * sin_sp * cos_st
local rdy = fdy
local rdz = WHEEL_RADIUS * sin_sp
entity.attach(28, 0, -1, -WHEEL_OX - fdx, WHEEL_OY - fdy, WHEEL_OZ - fdz)
entity.attach_turn(28, wheel_spin, steer_ang, 0)
entity.attach(29, 0, -1, WHEEL_OX - fdx, WHEEL_OY - fdy, WHEEL_OZ - fdz)
entity.attach_turn(29, wheel_spin, steer_ang, 0)
entity.attach(30, 0, -1, -WHEEL_OX, WHEEL_OY - rdy, -WHEEL_OZ - rdz)
entity.attach_turn(30, wheel_spin, 0, 0)
entity.attach(31, 0, -1, WHEEL_OX, WHEEL_OY - rdy, -WHEEL_OZ - rdz)
entity.attach_turn(31, wheel_spin, 0, 0)
end
function road_center_x(z)
return 24.0 * math.sin(z * 1.4) + 10.0 * (1.0 - math.cos(z * 2.6))
end
function road_yaw_at(z)
local x0 = road_center_x(z - 2.0)
local x1 = road_center_x(z + 2.0)
return math.atan2(x1 - x0, 4.0)
end
function point_seg_dist(px, pz, ax, az, bx, bz)
local vx = bx - ax
local vz = bz - az
local len2 = vx * vx + vz * vz
if len2 < 0.0001 then
local dx = px - ax
local dz = pz - az
return math.sqrt(dx * dx + dz * dz)
end
local t = math.clamp(((px - ax) * vx + (pz - az) * vz) / len2, 0.0, 1.0)
local dx = px - (ax + t * vx)
local dz = pz - (az + t * vz)
return math.sqrt(dx * dx + dz * dz)
end
neigh_pool_nidx = { -999999, -999999 }
neigh_jz = { -999999, -999999 }
neigh_min_x = { 999999, 999999 }
neigh_max_x = { -999999, -999999 }
neigh_min_z = { 999999, 999999 }
neigh_max_z = { -999999, -999999 }
neigh_seg_count = { 0, 0 }
neigh_seg_ax = { {}, {} }
neigh_seg_az = { {}, {} }
neigh_seg_bx = { {}, {} }
neigh_seg_bz = { {}, {} }
neigh_vseg_count = { 0, 0 }
neigh_vseg_cx = { {}, {} }
neigh_vseg_cz = { {}, {} }
neigh_vseg_ux = { {}, {} }
neigh_vseg_uz = { {}, {} }
neigh_vseg_top_y = { {}, {} }
neigh_vseg_slope = { {}, {} }
neigh_col_count = { 0, 0 }
neigh_col_x = { {}, {} }
neigh_col_z = { {}, {} }
neigh_col_ymin = { {}, {} }
neigh_col_ymax = { {}, {} }
neigh_col_hx = { {}, {} }
neigh_col_hz = { {}, {} }
neigh_col_fx = { {}, {} }
neigh_col_fz = { {}, {} }
neigh_col_rx = { {}, {} }
neigh_col_rz = { {}, {} }
gas_pool_gidx = { -999999, -999999, -999999, -999999 }
gas_base_idx = -999999
gas_x = { 0, 0, 0, 0 }
gas_y = { -100, -100, -100, -100 }
gas_z = { -999999, -999999, -999999, -999999 }
gas_fx = { 0, 0, 0, 0 }
gas_fz = { 1, 1, 1, 1 }
gas_rx = { 1, 1, 1, 1 }
gas_rz = { 0, 0, 0, 0 }
far_neigh_base_idx = -999999
road_lod1_base_idx = -999999
road_lod2_base_idx = -999999
road_lod3_base_idx = -999999
road_lod3_base_idx = -999999
neigh_last_check_z = -999999
gas_last_check_z = -999999
GAS_COL_BOXES = {
{ 0.0, 7.5, 9.5, 3.0, 4.3 },
{ -3.8, -2.5, 0.85, 2.1, 2.0 },
{ 3.8, -2.5, 0.85, 2.1, 2.0 },
{ -7.5, -5.0, 0.35, 0.35, 4.2 },
{ 7.5, -5.0, 0.35, 0.35, 4.2 },
{ -7.5, 0.0, 0.35, 0.35, 4.2 },
{ 7.5, 0.0, 0.35, 0.35, 4.2 },
{ -12.0, -8.5, 0.5, 0.5, 8.1 }
}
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
neigh_base_idx = 999999
function side_road_dist_at(x, z)
local best = 9999.0
for k = 1, ACTIVE_NEIGHS do
if math.abs(z - neigh_jz[k]) < 125.0 then
local cnt = neigh_seg_count[k]
local axt = neigh_seg_ax[k]
local azt = neigh_seg_az[k]
local bxt = neigh_seg_bx[k]
local bzt = neigh_seg_bz[k]
for j = 1, cnt do
local d = point_seg_dist(x, z, axt[j], azt[j], bxt[j], bzt[j])
if d < best then best = d end
end
end
end
return best
end
side_deck_blend = 0
side_deck_y = 0
side_deck_sx = 0
side_deck_sz = 0
function query_side_road_deck(x, z)
local best_blend = 0.0
local best_y = -9999.0
local best_sx = 0.0
local best_sz = 0.0
for k = 1, ACTIVE_NEIGHS do
if x >= neigh_min_x[k] and x <= neigh_max_x[k] and z >= neigh_min_z[k] and z <= neigh_max_z[k] then
local cnt = neigh_vseg_count[k]
local cxt = neigh_vseg_cx[k]
local czt = neigh_vseg_cz[k]
local uxt = neigh_vseg_ux[k]
local uzt = neigh_vseg_uz[k]
local tyt = neigh_vseg_top_y[k]
local slt = neigh_vseg_slope[k]
for j = 1, cnt do
local dx = x - cxt[j]
local dz = z - czt[j]
if math.abs(dx) < 10.5 and math.abs(dz) < 10.5 then
local ux = uxt[j]
local uz = uzt[j]
local along = dx * ux + dz * uz
local abs_along = math.abs(along)
if abs_along <= 6.0 then
local across = math.abs(dx * (-uz) + dz * ux)
if across <= SIDE_ROAD_TAPER then
local b = 1.0
if across > SIDE_ROAD_HALF then
b = (SIDE_ROAD_TAPER - across) / (SIDE_ROAD_TAPER - SIDE_ROAD_HALF)
end
if abs_along > 5.7 then
local eb = (6.0 - abs_along) / 0.3
if eb < b then b = eb end
end
local sl = slt[j]
local sy = tyt[j] + math.clamp(along, -5.7, 5.7) * sl
if b > 0 and (b > best_blend + 0.05 or (math.abs(b - best_blend) <= 0.05 and sy > best_y)) then
best_blend = b
best_y = sy
best_sx = ux * sl
best_sz = uz * sl
elseif b >= 0.99 and best_blend >= 0.99 and sy > best_y then
best_y = sy
best_sx = ux * sl
best_sz = uz * sl
end
end
end
end
end
end
end
side_deck_blend = best_blend
side_deck_y = best_y
side_deck_sx = best_sx
side_deck_sz = best_sz
return best_blend
end
function road_surface_offset_at(x, z)
local rx_center = road_center_x(z)
local ryaw = road_yaw_at(z)
local perp = math.abs(x - rx_center) * math.cos(ryaw)
if perp <= HIGHWAY_HALF_WIDTH then
return ROAD_SURFACE_OFFSET
end
local off = 0
if perp < HIGHWAY_TAPER_WIDTH then
off = ROAD_SURFACE_OFFSET * (HIGHWAY_TAPER_WIDTH - perp) / (HIGHWAY_TAPER_WIDTH - HIGHWAY_HALF_WIDTH)
end
local sd = side_road_dist_at(x, z)
if sd <= SIDE_ROAD_HALF then
return ROAD_SURFACE_OFFSET
elseif sd < SIDE_ROAD_TAPER then
local soff = ROAD_SURFACE_OFFSET * (SIDE_ROAD_TAPER - sd) / (SIDE_ROAD_TAPER - SIDE_ROAD_HALF)
if soff > off then off = soff end
end
return off
end
function surface_height_at(x, z)
return terrain.height(x, z) + road_surface_offset_at(x, z)
end
cached_node_h = {}
function road_node_raw_h(node_idx)
local ch = cached_node_h[node_idx]
if ch ~= nil then
return ch
end
local cz = node_idx * ROAD_Z_STEP
local cx = road_center_x(cz)
local yaw = road_yaw_at(cz)
local rx = math.cos(yaw)
local rz = -math.sin(yaw)
local hc = terrain.height(cx, cz)
local hp = terrain.height(cx + rx * 6.5, cz + rz * 6.5)
local hn = terrain.height(cx - rx * 6.5, cz - rz * 6.5)
ch = math.max(hc, math.max(hp, hn))
cached_node_h[node_idx] = ch
return ch
end
cached_road_idx = -999999
cached_road_y_prev = 4
cached_road_y_next = 4
cached_road_seg_len = 4
function compute_road_y_bounds(idx)
if idx == cached_road_idx then
return
end
cached_road_idx = idx
local z_prev = (idx - 0.5) * ROAD_Z_STEP
local x_prev = road_center_x(z_prev)
local z_next = (idx + 0.5) * ROAD_Z_STEP
local x_next = road_center_x(z_next)
local dx = x_next - x_prev
local dz = z_next - z_prev
cached_road_seg_len = math.max(1.0, math.sqrt(dx * dx + dz * dz))
local h_prev = road_node_raw_h(idx - 1)
local h_curr = road_node_raw_h(idx)
local h_next = road_node_raw_h(idx + 1)
cached_road_y_prev = (h_prev + h_curr) * 0.5 + ROAD_SURFACE_OFFSET
cached_road_y_next = (h_curr + h_next) * 0.5 + ROAD_SURFACE_OFFSET
end
function road_height_at_z(z)
local idx = math.floor(z / ROAD_Z_STEP + 0.5)
compute_road_y_bounds(idx)
local z_prev = (idx - 0.5) * ROAD_Z_STEP
local t = math.clamp((z - z_prev) / ROAD_Z_STEP, 0, 1)
return cached_road_y_prev + (cached_road_y_next - cached_road_y_prev) * t
end
function road_blend_at(x, z)
local rx_center = road_center_x(z)
local ryaw = road_yaw_at(z)
local perp = math.abs(x - rx_center) * math.cos(ryaw)
if perp <= HIGHWAY_HALF_WIDTH then
return 1.0
end
local b = 0.0
if perp < HIGHWAY_BLEND_WIDTH then
b = (HIGHWAY_BLEND_WIDTH - perp) / (HIGHWAY_BLEND_WIDTH - HIGHWAY_HALF_WIDTH)
end
local sd = side_road_dist_at(x, z)
if sd <= SIDE_ROAD_HALF then
return 1.0
elseif sd < SIDE_ROAD_TAPER then
local sb = (SIDE_ROAD_TAPER - sd) / (SIDE_ROAD_TAPER - SIDE_ROAD_HALF)
if sb > b then b = sb end
end
return b
end
hw_seg_cx = {}
hw_seg_cz = {}
hw_seg_ux = {}
hw_seg_uz = {}
hw_seg_top_y = {}
hw_seg_slope = {}
function place_road_segment(idx)
local slot = 1 + (idx - math.floor(idx / ROAD_SLOTS) * ROAD_SLOTS)
local cz = idx * ROAD_Z_STEP
local cx = road_center_x(cz)
local yaw = road_yaw_at(cz)
compute_road_y_bounds(idx)
local parity = idx - math.floor(idx / 2) * 2
local top_y = (cached_road_y_prev + cached_road_y_next) * 0.5 + parity * 0.002
local pitch = math.atan2(cached_road_y_next - cached_road_y_prev, cached_road_seg_len)
entity.place(slot, cx, top_y - 1.15, cz)
entity.yaw(slot, yaw)
entity.pitch(slot, pitch)
entity.roll(slot, 0)
if road_bodies[slot] ~= nil and road_bodies[slot] >= 0 then
body3d.place(road_bodies[slot], cx, top_y - ROAD_BODY_HALF_H, cz, yaw, pitch, 0)
end
hw_seg_cx[slot] = cx
hw_seg_cz[slot] = cz
hw_seg_ux[slot] = math.sin(yaw)
hw_seg_uz[slot] = math.cos(yaw)
hw_seg_top_y[slot] = top_y + ROAD_BODY_HALF_H * (1.0 / math.cos(pitch) - 1.0)
hw_seg_slope[slot] = (cached_road_y_next - cached_road_y_prev) / cached_road_seg_len
end
function place_far_road_seg(slot, z0, z1, y_tuck)
local x0 = road_center_x(z0)
local x1 = road_center_x(z1)
local y0 = road_height_at_z(z0)
local y1 = road_height_at_z(z1)
local cx = (x0 + x1) * 0.5
local cz = (z0 + z1) * 0.5
local top_y = (y0 + y1) * 0.5 - y_tuck
local dx = x1 - x0
local dz = z1 - z0
local horiz = math.max(0.1, math.sqrt(dx * dx + dz * dz))
local yaw = math.atan2(dx, dz)
local pitch = math.atan2(y1 - y0, horiz)
entity.place(slot, cx, top_y - 1.15, cz)
entity.yaw(slot, yaw)
entity.pitch(slot, pitch)
end
function place_lod1_behind_seg(idx)
local slot = ROAD_LOD1_BASE + (idx - math.floor(idx / ROAD_LOD1_BEHIND) * ROAD_LOD1_BEHIND)
place_far_road_seg(slot, (idx - 0.5) * ROAD_LOD1_STEP, (idx + 0.5) * ROAD_LOD1_STEP, 0.03)
end
function place_lod1_ahead_seg(idx)
local slot = ROAD_LOD1_BASE + ROAD_LOD1_BEHIND + (idx - math.floor(idx / ROAD_LOD1_AHEAD) * ROAD_LOD1_AHEAD)
place_far_road_seg(slot, (idx - 0.5) * ROAD_LOD1_STEP, (idx + 0.5) * ROAD_LOD1_STEP, 0.03)
end
function place_lod2_behind_seg(idx)
local slot = ROAD_LOD2_BASE + (idx - math.floor(idx / ROAD_LOD2_BEHIND) * ROAD_LOD2_BEHIND)
place_far_road_seg(slot, (idx - 0.5) * ROAD_LOD2_STEP, (idx + 0.5) * ROAD_LOD2_STEP, 0.06)
end
function place_lod2_ahead_seg(idx)
local slot = ROAD_LOD2_BASE + ROAD_LOD2_BEHIND + (idx - math.floor(idx / ROAD_LOD2_AHEAD) * ROAD_LOD2_AHEAD)
place_far_road_seg(slot, (idx - 0.5) * ROAD_LOD2_STEP, (idx + 0.5) * ROAD_LOD2_STEP, 0.06)
end
function place_lod3_behind_seg(idx)
local slot = ROAD_LOD3_BASE + (idx - math.floor(idx / ROAD_LOD3_BEHIND) * ROAD_LOD3_BEHIND)
place_far_road_seg(slot, (idx - 0.5) * ROAD_LOD3_STEP, (idx + 0.5) * ROAD_LOD3_STEP, 0.10)
end
function place_lod3_ahead_seg(idx)
local slot = ROAD_LOD3_BASE + ROAD_LOD3_BEHIND + (idx - math.floor(idx / ROAD_LOD3_AHEAD) * ROAD_LOD3_AHEAD)
place_far_road_seg(slot, (idx - 0.5) * ROAD_LOD3_STEP, (idx + 0.5) * ROAD_LOD3_STEP, 0.10)
end
function update_far_road_around(z_pos, force_all)
local l1_cur = math.floor(z_pos / ROAD_LOD1_STEP + 0.5)
if force_all or math.abs(l1_cur - road_lod1_base_idx) > 1 then
for b = 0, ROAD_LOD1_BEHIND - 1 do
place_lod1_behind_seg(l1_cur - 1 - b)
end
for a = 0, ROAD_LOD1_AHEAD - 1 do
place_lod1_ahead_seg(l1_cur + 3 + a)
end
road_lod1_base_idx = l1_cur
elseif l1_cur == road_lod1_base_idx + 1 then
place_lod1_behind_seg(l1_cur - 1)
place_lod1_ahead_seg(l1_cur + 3 + ROAD_LOD1_AHEAD - 1)
road_lod1_base_idx = l1_cur
elseif l1_cur == road_lod1_base_idx - 1 then
place_lod1_behind_seg(l1_cur - 1 - ROAD_LOD1_BEHIND + 1)
place_lod1_ahead_seg(l1_cur + 3)
road_lod1_base_idx = l1_cur
end
local l2_cur = math.floor(z_pos / ROAD_LOD2_STEP + 0.5)
if force_all or math.abs(l2_cur - road_lod2_base_idx) > 1 then
for b = 0, ROAD_LOD2_BEHIND - 1 do
place_lod2_behind_seg(l2_cur - ROAD_LOD2_BEHIND_OFF - b)
end
for a = 0, ROAD_LOD2_AHEAD - 1 do
place_lod2_ahead_seg(l2_cur + ROAD_LOD2_START_OFF + a)
end
road_lod2_base_idx = l2_cur
elseif l2_cur == road_lod2_base_idx + 1 then
place_lod2_behind_seg(l2_cur - ROAD_LOD2_BEHIND_OFF)
place_lod2_ahead_seg(l2_cur + ROAD_LOD2_START_OFF + ROAD_LOD2_AHEAD - 1)
road_lod2_base_idx = l2_cur
elseif l2_cur == road_lod2_base_idx - 1 then
place_lod2_behind_seg(l2_cur - ROAD_LOD2_BEHIND_OFF - ROAD_LOD2_BEHIND + 1)
place_lod2_ahead_seg(l2_cur + ROAD_LOD2_START_OFF)
road_lod2_base_idx = l2_cur
end
local l3_cur = math.floor(z_pos / ROAD_LOD3_STEP + 0.5)
if force_all or math.abs(l3_cur - road_lod3_base_idx) > 1 then
for b = 0, ROAD_LOD3_BEHIND - 1 do
place_lod3_behind_seg(l3_cur - ROAD_LOD3_BEHIND_OFF - b)
end
for a = 0, ROAD_LOD3_AHEAD - 1 do
place_lod3_ahead_seg(l3_cur + ROAD_LOD3_START_OFF + a)
end
road_lod3_base_idx = l3_cur
elseif l3_cur == road_lod3_base_idx + 1 then
place_lod3_behind_seg(l3_cur - ROAD_LOD3_BEHIND_OFF)
place_lod3_ahead_seg(l3_cur + ROAD_LOD3_START_OFF + ROAD_LOD3_AHEAD - 1)
road_lod3_base_idx = l3_cur
elseif l3_cur == road_lod3_base_idx - 1 then
place_lod3_behind_seg(l3_cur - ROAD_LOD3_BEHIND_OFF - ROAD_LOD3_BEHIND + 1)
place_lod3_ahead_seg(l3_cur + ROAD_LOD3_START_OFF)
road_lod3_base_idx = l3_cur
end
end
function update_road_around(z_pos, force_all)
local cur_idx = math.floor(z_pos / ROAD_Z_STEP + 0.5)
if not force_all and cur_idx == road_base_idx then
return
end
update_far_road_around(z_pos, force_all)
if not force_all and cur_idx == road_base_idx + 1 then
place_road_segment(cur_idx + ROAD_SLOTS - ROAD_BEHIND - 1)
road_base_idx = cur_idx
return
end
if not force_all and cur_idx == road_base_idx - 1 then
place_road_segment(cur_idx - ROAD_BEHIND)
road_base_idx = cur_idx
return
end
for i = 0, ROAD_SLOTS - 1 do
place_road_segment(cur_idx - ROAD_BEHIND + i)
end
road_base_idx = cur_idx
end
function neigh_hash(n_idx, k)
local v = math.sin(n_idx * 127.1 + k * 311.7) * 43758.5453
return v - math.floor(v)
end
function side_road_cross_h(px, pz, dir_x, dir_z)
local rx = -dir_z
local rz = dir_x
local hc = terrain.height(px, pz)
local hp = terrain.height(px + rx * 3.8, pz + rz * 3.8)
local hn = terrain.height(px - rx * 3.8, pz - rz * 3.8)
return math.max(hc, math.max(hp, hn))
end
function ground_building_y(bx, bz, fx, fz, hx, hz)
local h0 = terrain.height(bx, bz)
local h1 = terrain.height(bx + fx * hz, bz + fz * hz)
return math.min(h0, h1) - 0.42
end
function place_curved_street(pool_idx, base_slot, seg_idx, pts_x, pts_z, num_pts, forced_start_y, forced_end_y, out_y)
local raw_h = {}
local node_y = {}
for i = 1, num_pts do
if i == 1 and forced_start_y ~= nil then
raw_h[i] = forced_start_y
elseif i == num_pts and forced_end_y ~= nil then
raw_h[i] = forced_end_y
else
local i0 = math.max(1, i - 1)
local i1 = math.min(num_pts, i + 1)
local tx = pts_x[i1] - pts_x[i0]
local tz = pts_z[i1] - pts_z[i0]
local tl = math.max(0.01, math.sqrt(tx * tx + tz * tz))
raw_h[i] = side_road_cross_h(pts_x[i], pts_z[i], tx / tl, tz / tl)
end
node_y[i] = raw_h[i]
end
if forced_start_y ~= nil then
node_y[1] = forced_start_y
end
if forced_end_y ~= nil then
node_y[num_pts] = forced_end_y
end
for i = 2, num_pts - 1 do
local sm = 0.25 * node_y[i - 1] + 0.5 * node_y[i] + 0.25 * node_y[i + 1]
raw_h[i] = math.max(sm, raw_h[i] - 0.12)
end
for i = 2, num_pts - 1 do
node_y[i] = raw_h[i]
end
if out_y ~= nil then
for i = 1, num_pts do
out_y[i] = node_y[i]
end
end
local axt = neigh_seg_ax[pool_idx]
local azt = neigh_seg_az[pool_idx]
local bxt = neigh_seg_bx[pool_idx]
local bzt = neigh_seg_bz[pool_idx]
for i = 1, num_pts - 1 do
if seg_idx >= NEIGH_ROAD_SEGS then
break
end
local ax = pts_x[i]
local az = pts_z[i]
local bx = pts_x[i + 1]
local bz = pts_z[i + 1]
local ex = bx - ax
local ez = bz - az
local span_len = math.max(1.0, math.sqrt(ex * ex + ez * ez))
local ux = ex / span_len
local uz = ez / span_len
local eyaw = math.atan2(ux, uz)
local cx = (ax + bx) * 0.5
local cz = (az + bz) * 0.5
local y0 = node_y[i] + ROAD_SURFACE_OFFSET
local y1 = node_y[i + 1] + ROAD_SURFACE_OFFSET
local parity = seg_idx - math.floor(seg_idx / 2) * 2
local top_y = (y0 + y1) * 0.5 + parity * 0.002
local pitch = math.atan2(y1 - y0, span_len)
seg_idx = seg_idx + 1
local slot = base_slot + seg_idx - 1
entity.place(slot, cx, top_y - 1.15, cz)
entity.yaw(slot, eyaw)
entity.pitch(slot, pitch)
entity.roll(slot, 0)
if neigh_road_bodies[pool_idx] ~= nil and neigh_road_bodies[pool_idx][seg_idx] ~= nil and neigh_road_bodies[pool_idx][seg_idx] >= 0 then
body3d.place(neigh_road_bodies[pool_idx][seg_idx], cx, top_y - ROAD_BODY_HALF_H, cz, eyaw, pitch, 0)
end
neigh_vseg_cx[pool_idx][seg_idx] = cx
neigh_vseg_cz[pool_idx][seg_idx] = cz
neigh_vseg_ux[pool_idx][seg_idx] = ux
neigh_vseg_uz[pool_idx][seg_idx] = uz
neigh_vseg_top_y[pool_idx][seg_idx] = top_y + ROAD_BODY_HALF_H * (1.0 / math.cos(pitch) - 1.0)
neigh_vseg_slope[pool_idx][seg_idx] = (y1 - y0) / span_len
axt[seg_idx] = ax
azt[seg_idx] = az
bxt[seg_idx] = bx
bzt[seg_idx] = bz
end
return seg_idx
end
function add_street_lots(px_t, pz_t, n_nodes, idx_list, side_list, cand_x, cand_z, cand_fx, cand_fz, cand_cnt)
for idx_i = 1, #idx_list do
local ni = idx_list[idx_i]
local s_dir = side_list[idx_i]
local i0 = math.max(1, ni - 1)
local i1 = math.min(n_nodes, ni + 1)
local tx = px_t[i1] - px_t[i0]
local tz = pz_t[i1] - pz_t[i0]
local tl = math.max(0.01, math.sqrt(tx * tx + tz * tz))
local ux = tx / tl
local uz = tz / tl
local rx = uz
local rz = -ux
cand_cnt = cand_cnt + 1
cand_x[cand_cnt] = px_t[ni]
cand_z[cand_cnt] = pz_t[ni]
cand_fx[cand_cnt] = s_dir * rx
cand_fz[cand_cnt] = s_dir * rz
end
return cand_cnt
end
function place_neighborhood(pool_idx, n_idx)
if neigh_pool_nidx[pool_idx] == n_idx then
return
end
neigh_pool_nidx[pool_idx] = n_idx
local jz = NEIGH_FIRST_Z + n_idx * NEIGH_SPACING
local jx = road_center_x(jz)
local jyaw = road_yaw_at(jz)
local h_fx = math.sin(jyaw)
local h_fz = math.cos(jyaw)
local h_rx = h_fz
local h_rz = -h_fx
local side = 1
if (n_idx - math.floor(n_idx / 2) * 2) ~= 0 then
side = -1
end
local dir_x = side * h_rx
local dir_z = side * h_rz
neigh_jz[pool_idx] = jz
local base_slot = NEIGH_SLOT_BASE + (pool_idx - 1) * NEIGH_ENTITIES
local curve_sign = 1.0
if neigh_hash(n_idx, 1) < 0.5 then curve_sign = -1.0 end
local amp1 = (7.5 + neigh_hash(n_idx, 2) * 5.0) * curve_sign
local drift1 = (neigh_hash(n_idx, 3) - 0.5) * 14.0
local m_px = {}
local m_pz = {}
local m_y = {}
for i = 1, NEIGH_SPUR_PTS do
local t = (i - 1) / (NEIGH_SPUR_PTS - 1)
local d = NEIGH_JOIN_DIST + t * NEIGH_SPUR_LEN
-- Keep points 1-2 radial so the first mesh face sits square on the highway edge.
local curve_t = 0.0
if i >= 3 then
curve_t = (i - 2) / (NEIGH_SPUR_PTS - 2)
end
local lat = amp1 * math.sin(curve_t * 240.0) + (curve_t * curve_t) * drift1
m_px[i] = jx + dir_x * d + h_fx * lat
m_pz[i] = jz + dir_z * d + h_fz * lat
end
local hw_join_y = road_height_at_z(jz) - ROAD_SURFACE_OFFSET
local seg_idx = place_curved_street(pool_idx, base_slot, 0, m_px, m_pz, NEIGH_SPUR_PTS, hw_join_y, nil, m_y)
local loop_sign = -curve_sign
local loop_amp = 30.0 + neigh_hash(n_idx, 4) * 5.0
local l_px = {}
local l_pz = {}
l_px[1] = m_px[3]
l_pz[1] = m_pz[3]
l_px[11] = m_px[10]
l_pz[11] = m_pz[10]
for i = 2, 10 do
local u = (i - 1) / 10.0
local bx = m_px[3] + (m_px[10] - m_px[3]) * u
local bz = m_pz[3] + (m_pz[10] - m_pz[3]) * u
local bulge = 0.5 * (1.0 - math.cos(u * 360.0)) * loop_amp * loop_sign
l_px[i] = bx + h_fx * bulge
l_pz[i] = bz + h_fz * bulge
end
seg_idx = place_curved_street(pool_idx, base_slot, seg_idx, l_px, l_pz, 11, m_y[3], m_y[10], nil)
local lane_sign = -loop_sign
local lane_bend = (6.0 + neigh_hash(n_idx, 5) * 6.0) * curve_sign
local c_px = {}
local c_pz = {}
c_px[1] = m_px[5]
c_pz[1] = m_pz[5]
for i = 2, 7 do
local u = (i - 1) / 6.0
local out_lat = u * 40.0 * lane_sign
local along_d = (1.0 - math.cos(u * 180.0)) * 0.5 * 14.0 + math.sin(u * 180.0) * lane_bend
c_px[i] = m_px[5] + dir_x * along_d + h_fx * out_lat
c_pz[i] = m_pz[5] + dir_z * along_d + h_fz * out_lat
end
seg_idx = place_curved_street(pool_idx, base_slot, seg_idx, c_px, c_pz, 7, m_y[5], nil, nil)
neigh_seg_count[pool_idx] = seg_idx
neigh_vseg_count[pool_idx] = seg_idx
for u = seg_idx + 1, NEIGH_ROAD_SEGS do
entity.place(base_slot + u - 1, jx, -100, jz)
if neigh_road_bodies[pool_idx] ~= nil and neigh_road_bodies[pool_idx][u] ~= nil and neigh_road_bodies[pool_idx][u] >= 0 then
body3d.place(neigh_road_bodies[pool_idx][u], jx, -100, jz, 0, 0, 0)
end
end
local house_base = base_slot + NEIGH_ROAD_SEGS
local is_mall = (n_idx - math.floor(n_idx / 3) * 3) == 0
local mx = 0
local mz = 0
local my = -100
local myaw = 0
if is_mall then
local end_dx = m_px[13] - m_px[12]
local end_dz = m_pz[13] - m_pz[12]
local end_len = math.max(1.0, math.sqrt(end_dx * end_dx + end_dz * end_dz))
local end_ux = end_dx / end_len
local end_uz = end_dz / end_len
mx = m_px[13] + end_ux * 14.0
mz = m_pz[13] + end_uz * 14.0
myaw = math.atan2(-end_ux, -end_uz)
my = ground_building_y(mx, mz, math.sin(myaw), math.cos(myaw), 12.0, 7.0)
end
local cand_x = {}
local cand_z = {}
local cand_fx = {}
local cand_fz = {}
local cand_cnt = 0
cand_cnt = add_street_lots(m_px, m_pz, 13,
{ 4, 6, 8, 10, 12, 2, 3, 5, 7, 9, 11, 13, 13, 2 },
{ lane_sign, lane_sign, lane_sign, lane_sign, lane_sign, lane_sign, loop_sign, loop_sign, loop_sign, loop_sign, -lane_sign, -lane_sign, lane_sign, loop_sign },
cand_x, cand_z, cand_fx, cand_fz, cand_cnt)
cand_cnt = add_street_lots(l_px, l_pz, 11,
{ 2, 3, 4, 5, 6, 7, 8, 9, 10, 4, 6, 8 },
{ loop_sign, loop_sign, loop_sign, loop_sign, loop_sign, loop_sign, loop_sign, loop_sign, loop_sign, -loop_sign, -loop_sign, -loop_sign },
cand_x, cand_z, cand_fx, cand_fz, cand_cnt)
cand_cnt = add_street_lots(c_px, c_pz, 7,
{ 2, 4, 6, 3, 5, 7, 2, 4, 6 },
{ 1, 1, 1, -1, -1, -1, -1, -1, -1 },
cand_x, cand_z, cand_fx, cand_fz, cand_cnt)
local c_dx = c_px[7] - c_px[6]
local c_dz = c_pz[7] - c_pz[6]
local c_len = math.max(0.01, math.sqrt(c_dx * c_dx + c_dz * c_dz))
cand_cnt = cand_cnt + 1
cand_x[cand_cnt] = c_px[7]
cand_z[cand_cnt] = c_pz[7]
cand_fx[cand_cnt] = c_dx / c_len
cand_fz[cand_cnt] = c_dz / c_len
local col_cnt = 0
local cx_t = neigh_col_x[pool_idx]
local cz_t = neigh_col_z[pool_idx]
local cymin_t = neigh_col_ymin[pool_idx]
local cymax_t = neigh_col_ymax[pool_idx]
local chx_t = neigh_col_hx[pool_idx]
local chz_t = neigh_col_hz[pool_idx]
local cfx_t = neigh_col_fx[pool_idx]
local cfz_t = neigh_col_fz[pool_idx]
local crx_t = neigh_col_rx[pool_idx]
local crz_t = neigh_col_rz[pool_idx]
local vxt = neigh_vseg_cx[pool_idx]
local vzt = neigh_vseg_cz[pool_idx]
local axt = neigh_seg_ax[pool_idx]
local azt = neigh_seg_az[pool_idx]
local bxt = neigh_seg_bx[pool_idx]
local bzt = neigh_seg_bz[pool_idx]
local placed_r = {}
local h_idx = 0
for ci = 1, cand_cnt do
if h_idx >= NEIGH_HOUSES then
break
end
local spec = HOUSE_SPECS[h_idx + 1]
local bw = spec[2]
local bh = spec[3]
local bd = spec[4]
local setback = SIDE_ROAD_HALF + bd * 0.5 + 2.8 + (neigh_hash(n_idx, 10 + ci) - 0.5) * 1.2
local hx = cand_x[ci] + cand_fx[ci] * setback
local hz = cand_z[ci] + cand_fz[ci] * setback
local sep_r = bw * 0.49 + 0.3
local ok = true
local hwy_perp = math.abs(hx - road_center_x(hz)) * math.cos(road_yaw_at(hz))
if hwy_perp < HIGHWAY_TAPER_WIDTH + sep_r + 0.8 then
ok = false
end
if ok and is_mall then
local mdx = hx - mx
local mdz = hz - mz
if mdx * mdx + mdz * mdz < (13.0 + sep_r) * (13.0 + sep_r) then
ok = false
end
end
if ok then
for p = 1, col_cnt do
local dx = hx - cx_t[p]
local dz = hz - cz_t[p]
local min_sep = placed_r[p] + sep_r
if dx * dx + dz * dz < min_sep * min_sep then
ok = false
break
end
end
end
if ok then
local max_hd = bw
if bd > max_hd then max_hd = bd end
local min_rd = SIDE_ROAD_HALF + max_hd * 0.40 + 0.6
local min_rd2 = min_rd * min_rd
local broad = min_rd + 5.0
for j = 1, seg_idx do
if math.abs(hx - vxt[j]) < broad and math.abs(hz - vzt[j]) < broad then
local ax = axt[j]
local az = azt[j]
local vx = bxt[j] - ax
local vz = bzt[j] - az
local len2 = vx * vx + vz * vz
local t = 0.0
if len2 > 0.0001 then
t = math.clamp(((hx - ax) * vx + (hz - az) * vz) / len2, 0.0, 1.0)
end
local sdx = hx - (ax + t * vx)
local sdz = hz - (az + t * vz)
if sdx * sdx + sdz * sdz < min_rd2 then
ok = false
break
end
end
end
end
if ok then
h_idx = h_idx + 1
local slot = house_base + (h_idx - 1)
local hyaw = math.atan2(-cand_fx[ci], -cand_fz[ci]) + (neigh_hash(n_idx, 50 + ci) - 0.5) * 8.0
local hfx = math.sin(hyaw)
local hfz = math.cos(hyaw)
local hy = ground_building_y(hx, hz, hfx, hfz, bw * 0.5, bd * 0.5)
entity.place(slot, hx, hy, hz)
entity.yaw(slot, hyaw)
entity.pitch(slot, 0)
entity.roll(slot, 0)
col_cnt = col_cnt + 1
cx_t[col_cnt] = hx
cz_t[col_cnt] = hz
cymin_t[col_cnt] = hy
cymax_t[col_cnt] = hy + bh
chx_t[col_cnt] = bw * 0.5
chz_t[col_cnt] = bd * 0.5
cfx_t[col_cnt] = hfx
cfz_t[col_cnt] = hfz
crx_t[col_cnt] = hfz
crz_t[col_cnt] = -hfx
placed_r[col_cnt] = sep_r
end
end
for rem = h_idx + 1, NEIGH_HOUSES do
entity.place(house_base + (rem - 1), jx, -100, jz)
end
local mall_slot = house_base + NEIGH_HOUSES
if is_mall then
entity.place(mall_slot, mx, my, mz)
entity.yaw(mall_slot, myaw)
entity.pitch(mall_slot, 0)
entity.roll(mall_slot, 0)
col_cnt = col_cnt + 1
local mfx = math.sin(myaw)
local mfz = math.cos(myaw)
cx_t[col_cnt] = mx
cz_t[col_cnt] = mz
cymin_t[col_cnt] = my
cymax_t[col_cnt] = my + 8.4
chx_t[col_cnt] = 12.0
chz_t[col_cnt] = 7.0
cfx_t[col_cnt] = mfx
cfz_t[col_cnt] = mfz
crx_t[col_cnt] = mfz
crz_t[col_cnt] = -mfx
else
entity.place(mall_slot, jx, -100, jz)
end
neigh_col_count[pool_idx] = col_cnt
local minx = 999999.0
local maxx = -999999.0
local minz = 999999.0
local maxz = -999999.0
local vxt = neigh_vseg_cx[pool_idx]
local vzt = neigh_vseg_cz[pool_idx]
for j = 1, seg_idx do
if vxt[j] - 12.0 < minx then minx = vxt[j] - 12.0 end
if vxt[j] + 12.0 > maxx then maxx = vxt[j] + 12.0 end
if vzt[j] - 12.0 < minz then minz = vzt[j] - 12.0 end
if vzt[j] + 12.0 > maxz then maxz = vzt[j] + 12.0 end
end
for c = 1, col_cnt do
local pad = chx_t[c] + chz_t[c] + 4.0
if cx_t[c] - pad < minx then minx = cx_t[c] - pad end
if cx_t[c] + pad > maxx then maxx = cx_t[c] + pad end
if cz_t[c] - pad < minz then minz = cz_t[c] - pad end
if cz_t[c] + pad > maxz then maxz = cz_t[c] + pad end
end
neigh_min_x[pool_idx] = minx
neigh_max_x[pool_idx] = maxx
neigh_min_z[pool_idx] = minz
neigh_max_z[pool_idx] = maxz
end
function update_neighborhoods_around(z_pos, force_all)
local cur = math.floor((z_pos - NEIGH_FIRST_Z) / NEIGH_SPACING + 0.5)
if not force_all and cur == neigh_base_idx then
return
end
neigh_base_idx = cur
local n0 = cur
local n1 = cur + 1
local p0 = 1 + (n0 - math.floor(n0 / ACTIVE_NEIGHS) * ACTIVE_NEIGHS)
local p1 = 1 + (n1 - math.floor(n1 / ACTIVE_NEIGHS) * ACTIVE_NEIGHS)
place_neighborhood(p0, n0)
place_neighborhood(p1, n1)
if force_all or cur ~= far_neigh_base_idx then
far_neigh_base_idx = cur
for f = 1, FAR_NEIGHS do
local fn_idx
if f <= FAR_NEIGHS_BEHIND then
fn_idx = cur - f
else
fn_idx = cur + 1 + (f - FAR_NEIGHS_BEHIND)
end
local jz = NEIGH_FIRST_Z + fn_idx * NEIGH_SPACING
local jx = road_center_x(jz)
local jyaw = road_yaw_at(jz)
local h_fx = math.sin(jyaw)
local h_fz = math.cos(jyaw)
local h_rx = h_fz
local h_rz = -h_fx
local side = 1
if (fn_idx - math.floor(fn_idx / 2) * 2) ~= 0 then
side = -1
end
local dir_x = side * h_rx
local dir_z = side * h_rz
local dist_center = HIGHWAY_MODEL_WIDTH * 0.5 - 0.55 + 54.64
local fx = jx + dir_x * dist_center
local fz = jz + dir_z * dist_center
local fy = road_height_at_z(jz)
local fyaw = math.atan2(dir_x, dir_z)
local fslot = FAR_NEIGH_SLOT_BASE + (f - 1)
entity.place(fslot, fx, fy - 1.5, fz)
entity.yaw(fslot, fyaw)
entity.pitch(fslot, 0)
entity.roll(fslot, 0)
end
end
end
gas_deck_y = 0
function place_gas_station(pool_idx, g_idx)
if gas_pool_gidx[pool_idx] == g_idx then
return
end
gas_pool_gidx[pool_idx] = g_idx
local gz = GAS_FIRST_Z + g_idx * GAS_SPACING
local cx = road_center_x(gz)
local cyaw = road_yaw_at(gz)
local h_fx = math.sin(cyaw)
local h_fz = math.cos(cyaw)
local h_rx = h_fz
local h_rz = -h_fx
local side = 1
if (g_idx - math.floor(g_idx / 2) * 2) ~= 0 then
side = -1
end
local dir_x = side * h_rx
local dir_z = side * h_rz
local gx = cx + dir_x * GAS_JOIN_DIST
local gzp = gz + dir_z * GAS_JOIN_DIST
local gy = road_height_at_z(gz)
local gyaw = math.atan2(dir_x, dir_z)
gas_x[pool_idx] = gx
gas_y[pool_idx] = gy
gas_z[pool_idx] = gzp
gas_fx[pool_idx] = dir_x
gas_fz[pool_idx] = dir_z
gas_rx[pool_idx] = dir_z
gas_rz[pool_idx] = -dir_x
local slot = GAS_SLOT_BASE + (pool_idx - 1)
entity.place(slot, gx, gy - 1.2, gzp)
entity.yaw(slot, gyaw)
entity.pitch(slot, 0)
entity.roll(slot, 0)
end
function update_gas_stations_around(z_pos, force_all)
local cur = math.floor((z_pos - GAS_FIRST_Z) / GAS_SPACING + 0.5)
if not force_all and cur == gas_base_idx then
return
end
gas_base_idx = cur
for i = 0, ACTIVE_GAS - 1 do
local gi = cur - 1 + i
local pi = 1 + (gi - math.floor(gi / ACTIVE_GAS) * ACTIVE_GAS)
place_gas_station(pi, gi)
end
end
function query_gas_station_deck(x, z)
local best_blend = 0.0
local best_y = -9999.0
for k = 1, ACTIVE_GAS do
local dx = x - gas_x[k]
local dz = z - gas_z[k]
if math.abs(dx) < 22.0 and math.abs(dz) < 22.0 then
local lx = dx * gas_rx[k] + dz * gas_rz[k]
local lz = dx * gas_fx[k] + dz * gas_fz[k]
local ox = math.max(0.0, math.abs(lx) - GAS_HALF_W)
local oz = math.max(0.0, math.abs(lz) - GAS_HALF_D)
local edge_d = math.max(ox, oz)
if edge_d <= GAS_DECK_TAPER then
local b = 1.0
if edge_d > 0.0 then
b = (GAS_DECK_TAPER - edge_d) / GAS_DECK_TAPER
end
if b > best_blend then
best_blend = b
best_y = gas_y[k]
end
end
end
end
gas_deck_y = best_y
return best_blend
end
function near_any_gas_station(x, z, pad)
for k = 1, ACTIVE_GAS do
if math.abs(x - gas_x[k]) < 20.0 + pad and math.abs(z - gas_z[k]) < 20.0 + pad then
return true
end
end
return false
end
function update_car_fuel(dt, throttle, boost)
car_refueling = 0
if car_speed < 6.0 and car_fuel < 100.0 then
for k = 1, ACTIVE_GAS do
local dx = car_x - gas_x[k]
local dz = car_z - gas_z[k]
if math.abs(dx) < 16.0 and math.abs(dz) < 16.0 then
local lx = dx * gas_rx[k] + dz * gas_rz[k]
local lz = dx * gas_fx[k] + dz * gas_fz[k]
if math.abs(lx) <= 9.5 and lz >= -6.8 and lz <= 2.5 and math.abs(car_y - gas_y[k]) < 1.5 then
car_refueling = 1
car_fuel = math.min(100.0, car_fuel + FUEL_REFILL_RATE * dt)
break
end
end
end
end
if car_refueling == 0 and throttle > 0 then
local burn = FUEL_BURN_BASE
if boost > 0 then
burn = burn + FUEL_BURN_BOOST
end
car_fuel = math.max(0.0, car_fuel - burn * throttle * dt)
end
end
function place_car_on_road(z_pos)
update_road_around(z_pos, false)
local rx_pos = road_center_x(z_pos)
local yaw = road_yaw_at(z_pos)
local fx = math.sin(yaw)
local fz = math.cos(yaw)
local rx = fz
local rz = -fx
car_x = rx_pos + rx * HIGHWAY_SPAWN_LANE
car_z = z_pos + rz * HIGHWAY_SPAWN_LANE
car_yaw = yaw
car_yaw_rate = 0
eval_surface_at(car_x, car_z, fx, fz, rx, rz)
car_pitch = surf_pitch_out
car_roll = surf_roll_out
car_y = surf_y_out
last_eval_x = car_x
last_eval_z = car_z
last_eval_y = surf_y_out
last_eval_pitch = surf_pitch_out
last_eval_roll = surf_roll_out
last_eval_on_road = surf_on_road_out
car_vx = 0
car_vy = 0
car_vz = 0
car_pitch_rate = 0
car_roll_rate = 0
car_speed = 0
car_fwd_speed = 0
car_lat_speed = 0
car_gear = 1
car_revs = 0
car_rpm = 1000
shift_timer = 0
car_grounded = 1
car_wheels_grounded = 4
car_on_road = 1
steer_cur = 0
susp_pitch = 0
susp_roll = 0
prev_fwd_vel = 0
wheel_spin = 0
crash_cooldown = 0
last_px = car_x
last_pz = car_z
end
function cleanup_physics3d()
if car_body >= 0 then
body3d.remove(car_body)
car_body = -1
end
for slot = 1, ROAD_SLOTS do
if road_bodies[slot] ~= nil and road_bodies[slot] >= 0 then
body3d.remove(road_bodies[slot])
road_bodies[slot] = -1
end
end
for k = 1, ACTIVE_NEIGHS do
if neigh_road_bodies[k] ~= nil then
for i = 1, NEIGH_ROAD_SEGS do
if neigh_road_bodies[k][i] ~= nil and neigh_road_bodies[k][i] >= 0 then
body3d.remove(neigh_road_bodies[k][i])
neigh_road_bodies[k][i] = -1
end
end
end
end
end
function start()
init_gauge_geometry()
world.tick_rate(60)
cleanup_physics3d()
cached_node_h = {}
cached_road_idx = -999999
physics3d.rate(10)
physics3d.gravity(0, -25, 0)
physics3d.iterations(4)
physics3d.sleep_distance(120)
physics3d.threads(1)
last_phys_step = physics3d.stats(5)
sky.hour(15.0)
sky.speed(0)
terrain.seed(1)
terrain.base(4)
terrain.limits(1, 48)
terrain.layer(0, 1, 12, 96)
terrain.layer(1, 1, 4, 42)
for slot = 1, ROAD_SLOTS do
entity.spawn(slot, 0, 0, 0, HIGHWAY_MODEL_WIDTH, 1.15, 5.8, 1, 1, 1)
entity.model(slot, 1)
entity.solid(slot, 0)
entity.gravity(slot, 0)
entity.shadow(slot, 0)
entity.cast_shadow(slot, 0)
local rb = body3d.create(0, 0, -100, 0, HIGHWAY_MODEL_WIDTH, 1.15, 5.8, 1.0, 0)
body3d.material(rb, 0.85, 0.0, 1.0)
body3d.filter(rb, 2, 65535)
road_bodies[slot] = rb
end
for i = 0, ROAD_LOD1_SLOTS - 1 do
local s = ROAD_LOD1_BASE + i
entity.spawn(s, 0, -100, 0, HIGHWAY_MODEL_WIDTH, 1.15, ROAD_LOD1_LEN, 1, 1, 1)
entity.model(s, 9)
entity.solid(s, 0)
entity.cast_shadow(s, 0)
end
for i = 0, ROAD_LOD2_SLOTS - 1 do
local s = ROAD_LOD2_BASE + i
entity.spawn(s, 0, -100, 0, HIGHWAY_MODEL_WIDTH, 1.15, ROAD_LOD2_LEN, 1, 1, 1)
entity.model(s, 10)
entity.solid(s, 0)
entity.cast_shadow(s, 0)
end
for i = 0, ROAD_LOD3_SLOTS - 1 do
local s = ROAD_LOD3_BASE + i
entity.spawn(s, 0, -100, 0, HIGHWAY_MODEL_WIDTH, 1.15, ROAD_LOD3_LEN, 1, 1, 1)
entity.model(s, 12)
entity.solid(s, 0)
entity.cast_shadow(s, 0)
end
for i = 0, FAR_NEIGHS - 1 do
local s = FAR_NEIGH_SLOT_BASE + i
entity.spawn(s, 0, -100, 0, 72.0, 9.1, 109.28, 1, 1, 1)
entity.model(s, 11)
entity.solid(s, 0)
entity.cast_shadow(s, 2)
end
road_lod1_base_idx = -999999
road_lod2_base_idx = -999999
road_lod3_base_idx = -999999
road_lod3_base_idx = -999999
far_neigh_base_idx = -999999
neigh_last_check_z = 0
gas_last_check_z = 0
update_road_around(0, true)
for k = 1, ACTIVE_NEIGHS do
neigh_pool_nidx[k] = -999999
neigh_road_bodies[k] = {}
local base_slot = NEIGH_SLOT_BASE + (k - 1) * NEIGH_ENTITIES
for i = 0, NEIGH_ROAD_SEGS - 1 do
local s = base_slot + i
entity.spawn(s, 0, -50, 0, SIDE_ROAD_WIDTH, 1.15, SIDE_ROAD_SEG_LEN, 1, 1, 1)
entity.model(s, 2)
entity.solid(s, 0)
entity.gravity(s, 0)
entity.shadow(s, 0)
entity.cast_shadow(s, 0)
local srb = body3d.create(0, 0, -100, 0, SIDE_ROAD_WIDTH, 1.15, SIDE_ROAD_SEG_LEN, 1.0, 0)
body3d.material(srb, 0.85, 0.0, 1.0)
body3d.filter(srb, 2, 65535)
neigh_road_bodies[k][i + 1] = srb
end
for i = 0, NEIGH_HOUSES - 1 do
local s = base_slot + NEIGH_ROAD_SEGS + i
local spec = HOUSE_SPECS[i + 1]
entity.spawn(s, 0, -50, 0, spec[2], spec[3], spec[4], 1, 1, 1)
entity.model(s, spec[1])
entity.solid(s, 0)
entity.gravity(s, 0)
entity.shadow(s, 0)
entity.cast_shadow(s, 2)
end
local mall_slot = base_slot + NEIGH_ROAD_SEGS + NEIGH_HOUSES
entity.spawn(mall_slot, 0, -100, 0, 24.0, 8.4, 14.0, 1, 1, 1)
entity.model(mall_slot, 6)
entity.solid(mall_slot, 0)
entity.gravity(mall_slot, 0)
entity.shadow(mall_slot, 0)
entity.cast_shadow(mall_slot, 2)
end
update_neighborhoods_around(0, true)
for k = 1, ACTIVE_GAS do
gas_pool_gidx[k] = -999999
local gs_slot = GAS_SLOT_BASE + (k - 1)
entity.spawn(gs_slot, 0, -100, 0, 28.0, 9.3, 22.0, 1, 1, 1)
entity.model(gs_slot, 8)
entity.solid(gs_slot, 0)
entity.gravity(gs_slot, 0)
entity.shadow(gs_slot, 0)
entity.cast_shadow(gs_slot, 2)
end
update_gas_stations_around(0, true)
car_fuel = 100.0
car_refueling = 0
world.render_distance(6, 8)
config.set("lod.terrain_detail", 2)
config.set("lod.far_ring", 2)
config.set("lod.governor", 1)
config.set("render.shadows", 0)
shadow.enable(1)
shadow.resolution(512)
shadow.scale(0.60)
shadow.light_scale(1.12)
shadow.indirect(0.38)
shadow.distance(32)
shadow.lod(1, 128, 160)
shadow.lod(2, 360, 64)
place_car_on_road(0)
entity.spawn(0, car_x, car_y, car_z, 1.8, 1.06, 4.24, 1, 1, 1)
entity.model(0, 0)
entity.shadow(0, 0)
entity.cast_shadow(0, 1)
entity.solid(0, 0)
entity.gravity(0, 0)
entity.yaw(0, car_yaw)
entity.pitch(0, car_pitch)
entity.roll(0, car_roll)
car_body = body3d.create(0, car_x, car_y + CAR_BODY_HALF_H, car_z, 1.8, 1.28, 4.24, 1.5, 1)
body3d.material(car_body, 0.25, 0.1, 1.5)
body3d.damping(car_body, 0.05, 0.4)
body3d.filter(car_body, 1, 65535)
body3d.place(car_body, car_x, car_y + CAR_BODY_HALF_H, car_z, car_yaw, car_pitch, car_roll)
spawn_wheels()
player.speed(0)
player.jump(0)
cam_follow_yaw = car_yaw
cam_pull_accum_yaw = 0
cam_pull_accum_pitch = 0
player.look(math.floor(car_yaw + 0.5), -12)
camera.follow(0, 6.8, 2.2, 0.22)
lock_mouse()
for i = 0, 5 do
sound.at(i, car_x, car_y, car_z, ENGINE_SOUND_RANGE)
sound.pitch(i, math.clamp(car_rpm / ((i + 1) * 1000.0), 0.5, 2.0))
end
play_sound(0, 0.38, 0, true)
play_sound(1, 0.0, 0, true)
play_sound(2, 0.0, 0, true)
play_sound(3, 0.0, 0, true)
play_sound(4, 0.0, 0, true)
play_sound(5, 0.0, 0, true)
play_sound(7, 0.0, 0, true)
play_sound(8, 0.0, 0, true)
play_sound(10, 0.0, 0, true)
shader_mode = 0
shader_boost_amt = 0
shader_crash_flash = 0
apply_shader_mode()
end
function reset_car()
update_road_around(0, true)
update_neighborhoods_around(0, true)
update_gas_stations_around(0, true)
car_fuel = 100.0
car_refueling = 0
place_car_on_road(0)
entity.place(0, car_x, car_y, car_z)
entity.velocity(0, 0, 0, 0)
entity.yaw(0, car_yaw)
entity.pitch(0, car_pitch)
entity.roll(0, car_roll)
if car_body >= 0 then
body3d.place(car_body, car_x, car_y + CAR_BODY_HALF_H, car_z, car_yaw, car_pitch, car_roll)
body3d.velocity(car_body, 0, 0, 0)
body3d.angular(car_body, 0, 0, 0)
end
player.teleport(car_x, car_y + 1, car_z)
cam_follow_yaw = car_yaw
cam_pull_accum_yaw = 0
cam_pull_accum_pitch = 0
car_rpm = 1000
shift_timer = 0
crash_cooldown = 0
shader_boost_amt = 0
shader_crash_flash = 0
set_sound_volume(10, 0.0)
skid_dist = 0
player.look(math.floor(car_yaw + 0.5), -12)
end
ENGINE_SOUND_RANGE = 45.0
audio_lo = 0
audio_hi = 1
wind_low_vol = 0
wind_high_vol = 0
function update_wind_audio(speed_mps)
local mph = math.abs(speed_mps) * MPS_TO_MPH
local low_norm = math.clamp((mph - 10.0) / 70.0, 0.0, 1.0)
local high_norm = math.clamp((mph - 28.0) / (MAX_SPEED_MPH - 28.0), 0.0, 1.0)
wind_low_vol = low_norm * math.sqrt(low_norm) * 0.42
wind_high_vol = (high_norm * high_norm) * 0.48
set_sound_volume(7, wind_low_vol)
set_sound_volume(8, wind_high_vol)
end
function update_engine_audio(throttle)
local band = math.clamp((car_rpm - 1000.0) / 1000.0, 0.0, 5.0)
local load = 0.36 + throttle * 0.28 + (band / 5.0) * 0.26
if shift_timer > 0 then
load = load * 0.55
end
local lo = math.floor(band)
local hi = math.min(5, lo + 1)
if lo ~= audio_lo then
if audio_lo ~= hi then set_sound_volume(audio_lo, 0.0) end
audio_lo = lo
end
if hi ~= audio_hi then
if audio_hi ~= lo then set_sound_volume(audio_hi, 0.0) end
audio_hi = hi
end
local frac = band - lo
sound.at(lo, car_x, car_y, car_z, ENGINE_SOUND_RANGE)
sound.pitch(lo, math.clamp(car_rpm / ((lo + 1) * 1000.0), 0.5, 2.0))
set_sound_volume(lo, (1.0 - frac) * load)
if hi ~= lo then
sound.at(hi, car_x, car_y, car_z, ENGINE_SOUND_RANGE)
sound.pitch(hi, math.clamp(car_rpm / ((hi + 1) * 1000.0), 0.5, 2.0))
set_sound_volume(hi, frac * load)
end
update_wind_audio(car_speed)
end
function update_gear_and_revs(dt, fwd_vel, throttle)
if fwd_vel < -0.4 then
car_gear = -1
local rev_mph = math.abs(fwd_vel) * MPS_TO_MPH
local target_rpm = math.clamp(1000.0 + (rev_mph / 25.0) * 5000.0, 1000.0, 6000.0)
car_rpm = car_rpm + (target_rpm - car_rpm) * math.min(1, 10.0 * dt)
car_revs = (car_rpm - 1000.0) / 5000.0
update_engine_audio(throttle)
return
end
local mph = math.max(0.0, fwd_vel * MPS_TO_MPH)
local g = car_gear
if g < 1 then
g = 1
end
if g < 6 and mph >= GEAR_MAX_MPH[g] and shift_timer <= 0 then
g = g + 1
elseif g > 1 and mph < GEAR_DOWN_MPH[g] and shift_timer <= 0 then
g = g - 1
end
if g > car_gear and car_gear >= 1 then
shift_timer = 0.18
susp_pitch = math.clamp(susp_pitch - 1.2, -2.5, 2.5)
sound.at(6, car_x, car_y, car_z, ENGINE_SOUND_RANGE)
play_sound(6, 0.55, 0, false)
end
car_gear = g
local gear_top = GEAR_MAX_MPH[g]
local target_rpm = math.max(1000.0, (mph / gear_top) * 6000.0)
if mph < 1.5 and throttle > 0 then
target_rpm = math.max(target_rpm, 1000.0 + throttle * 900.0)
end
if shift_timer > 0 then
target_rpm = math.max(1000.0, target_rpm - 700.0)
end
target_rpm = math.clamp(target_rpm, 1000.0, 6000.0)
car_rpm = car_rpm + (target_rpm - car_rpm) * math.min(1, 14.0 * dt)
car_revs = math.clamp((car_rpm - 1000.0) / 5000.0, 0.0, 1.0)
update_engine_audio(throttle)
end
surf_y_out = 0
surf_pitch_out = 0
surf_roll_out = 0
surf_on_road_out = 0
surf_rblend_out = 0
last_eval_x = 999999
last_eval_z = 999999
last_eval_y = 0
last_eval_pitch = 0
last_eval_roll = 0
last_eval_on_road = 0
hw_deck_blend = 0
hw_deck_y = 0
hw_deck_across = 9999
function query_highway_deck(px, pz)
local rx_c = road_center_x(pz)
local approx_dx = math.abs(px - rx_c)
if approx_dx > 10.5 then
hw_deck_blend = 0.0
hw_deck_y = -9999.0
hw_deck_across = approx_dx
return 0.0
end
local best_blend = 0.0
local best_y = -9999.0
local best_across = 9999.0
local base_idx = math.floor(pz / ROAD_Z_STEP + 0.5)
for off = -1, 1 do
local idx = base_idx + off
local slot = 1 + (idx - math.floor(idx / ROAD_SLOTS) * ROAD_SLOTS)
local scx = hw_seg_cx[slot]
if scx ~= nil then
local dx = px - scx
local dz = pz - hw_seg_cz[slot]
local ux = hw_seg_ux[slot]
local uz = hw_seg_uz[slot]
local along = dx * ux + dz * uz
local abs_along = math.abs(along)
if abs_along <= 3.15 then
local across = math.abs(dx * (-uz) + dz * ux)
if across <= HIGHWAY_TAPER_WIDTH then
local b = 1.0
if across > HIGHWAY_HALF_WIDTH then
b = (HIGHWAY_TAPER_WIDTH - across) / (HIGHWAY_TAPER_WIDTH - HIGHWAY_HALF_WIDTH)
end
if abs_along > 2.9 then
local eb = (3.15 - abs_along) / 0.25
if eb < b then b = eb end
end
local sy = hw_seg_top_y[slot] + math.clamp(along, -2.9, 2.9) * hw_seg_slope[slot]
if b > 0 and (b > best_blend + 0.05 or (math.abs(b - best_blend) <= 0.05 and sy > best_y)) then
best_blend = b
best_y = sy
best_across = across
elseif b >= 0.99 and best_blend >= 0.99 and sy > best_y then
best_y = sy
best_across = across
end
end
end
end
end
hw_deck_blend = best_blend
hw_deck_y = best_y
hw_deck_across = best_across
return best_blend
end
samp_y_out = 0
samp_rblend_out = 0
samp_hw_across_out = 9999
samp_sr_blend_out = 0
samp_gs_blend_out = 0
function sample_surface_point(px, pz)
local hw_b = query_highway_deck(px, pz)
local hw_y = hw_deck_y
local hw_ac = hw_deck_across
local sr_b = 0.0
local sr_y = -9999.0
local gs_b = 0.0
local gs_y = -9999.0
if hw_ac > 4.2 then
sr_b = query_side_road_deck(px, pz)
sr_y = side_deck_y
gs_b = query_gas_station_deck(px, pz)
gs_y = gas_deck_y
end
local rb = 0.0
local ry = 0.0
if hw_b > 0 and sr_b > 0 then
if hw_y >= sr_y then
rb = hw_b
ry = hw_y
else
rb = sr_b
ry = sr_y
end
elseif hw_b > 0 then
rb = hw_b
ry = hw_y
elseif sr_b > 0 then
rb = sr_b
ry = sr_y
end
if gs_b > 0 and (rb == 0 or gs_b > rb + 0.05 or (gs_b >= 0.99 and gs_y >= ry)) then
rb = gs_b
ry = gs_y
end
samp_rblend_out = rb
samp_hw_across_out = hw_ac
samp_sr_blend_out = sr_b
samp_gs_blend_out = gs_b
if rb >= 0.999 then
samp_y_out = ry
else
local th = terrain.height(px, pz)
if rb > 0 then
samp_y_out = th + (ry - th) * rb
else
samp_y_out = th
end
end
return samp_y_out
end
function near_any_neighborhood(x, z, pad)
for k = 1, ACTIVE_NEIGHS do
if x >= neigh_min_x[k] - pad and x <= neigh_max_x[k] + pad and z >= neigh_min_z[k] - pad and z <= neigh_max_z[k] + pad then
return true
end
end
return false
end
function eval_hw_point_fast(px, pz, s1, s2, s3)
local best_y = -9999.0
local scx = hw_seg_cx[s1]
if scx ~= nil then
local along = (px - scx) * hw_seg_ux[s1] + (pz - hw_seg_cz[s1]) * hw_seg_uz[s1]
if math.abs(along) <= 3.15 then
best_y = hw_seg_top_y[s1] + math.clamp(along, -2.9, 2.9) * hw_seg_slope[s1]
end
end
scx = hw_seg_cx[s2]
if scx ~= nil then
local along = (px - scx) * hw_seg_ux[s2] + (pz - hw_seg_cz[s2]) * hw_seg_uz[s2]
if math.abs(along) <= 3.15 then
local sy = hw_seg_top_y[s2] + math.clamp(along, -2.9, 2.9) * hw_seg_slope[s2]
if sy > best_y then best_y = sy end
end
end
scx = hw_seg_cx[s3]
if scx ~= nil then
local along = (px - scx) * hw_seg_ux[s3] + (pz - hw_seg_cz[s3]) * hw_seg_uz[s3]
if math.abs(along) <= 3.15 then
local sy = hw_seg_top_y[s3] + math.clamp(along, -2.9, 2.9) * hw_seg_slope[s3]
if sy > best_y then best_y = sy end
end
end
return best_y
end
function eval_surface_at(x, z, fx, fz, rx, rz)
local h_c = sample_surface_point(x, z)
local c_rblend = samp_rblend_out
local c_hw_across = samp_hw_across_out
local c_sr_blend = samp_sr_blend_out
local c_gs_blend = samp_gs_blend_out
local flx = x + fx * WHEEL_OZ - rx * WHEEL_OX
local flz = z + fz * WHEEL_OZ - rz * WHEEL_OX
local frx = x + fx * WHEEL_OZ + rx * WHEEL_OX
local frz = z + fz * WHEEL_OZ + rz * WHEEL_OX
local rlx = x - fx * WHEEL_OZ - rx * WHEEL_OX
local rlz = z - fz * WHEEL_OZ - rz * WHEEL_OX
local rrx = x - fx * WHEEL_OZ + rx * WHEEL_OX
local rrz = z - fz * WHEEL_OZ + rz * WHEEL_OX
local h_fl, h_fr, h_rl, h_rr
if c_rblend >= 0.999 and c_hw_across <= HIGHWAY_HALF_WIDTH - 0.5 then
local base_idx = math.floor(z / ROAD_Z_STEP + 0.5)
local idx1 = base_idx - 1
local idx2 = base_idx
local idx3 = base_idx + 1
local s1 = 1 + (idx1 - math.floor(idx1 / ROAD_SLOTS) * ROAD_SLOTS)
local s2 = 1 + (idx2 - math.floor(idx2 / ROAD_SLOTS) * ROAD_SLOTS)
local s3 = 1 + (idx3 - math.floor(idx3 / ROAD_SLOTS) * ROAD_SLOTS)
h_fl = eval_hw_point_fast(flx, flz, s1, s2, s3)
h_fr = eval_hw_point_fast(frx, frz, s1, s2, s3)
h_rl = eval_hw_point_fast(rlx, rlz, s1, s2, s3)
h_rr = eval_hw_point_fast(rrx, rrz, s1, s2, s3)
if h_fl < -9000 then h_fl = h_c end
if h_fr < -9000 then h_fr = h_c end
if h_rl < -9000 then h_rl = h_c end
if h_rr < -9000 then h_rr = h_c end
elseif c_rblend <= 0.001 and c_hw_across > HIGHWAY_TAPER_WIDTH + 2.5 and not near_any_neighborhood(x, z, 3.0) and not near_any_gas_station(x, z, 3.0) then
h_fl = terrain.height(flx, flz)
h_fr = terrain.height(frx, frz)
h_rl = terrain.height(rlx, rlz)
h_rr = terrain.height(rrx, rrz)
else
h_fl = sample_surface_point(flx, flz)
h_fr = sample_surface_point(frx, frz)
h_rl = sample_surface_point(rlx, rlz)
h_rr = sample_surface_point(rrx, rrz)
end
local h_front = (h_fl + h_fr) * 0.5
local h_back = (h_rl + h_rr) * 0.5
local h_left = (h_fl + h_rl) * 0.5
local h_right = (h_fr + h_rr) * 0.5
surf_rblend_out = c_rblend
surf_pitch_out = math.atan2(h_front - h_back, WHEEL_OZ * 2.0)
surf_roll_out = math.atan2(h_left - h_right, WHEEL_OX * 2.0)
local h_avg = (h_fl + h_fr + h_rl + h_rr) * 0.25
local h_top = math.max(h_avg, h_c)
if c_rblend >= 0.999 then
surf_y_out = h_top + CAR_RIDE_CLEARANCE
else
surf_y_out = math.max(h_top + CAR_RIDE_CLEARANCE, h_c + 0.05)
end
if c_hw_across <= HIGHWAY_HALF_WIDTH - 0.3 or c_sr_blend >= 0.99 or c_gs_blend >= 0.99 then
surf_on_road_out = 1
elseif c_hw_across <= HIGHWAY_HALF_WIDTH then
surf_on_road_out = 2
else
surf_on_road_out = 0
end
end
col_out_x = 0
col_out_z = 0
col_hit = 0
col_nx = 0
col_nz = 0
col_max_vn = 0
obb_pen_out = 0
obb_nx_out = 0
obb_nz_out = 0
function test_sphere_obb(sx, sz, rad, bx, bz, hx, hz, bfx, bfz, brx, brz)
local dx = sx - bx
local dz = sz - bz
local lx = dx * brx + dz * brz
local lz = dx * bfx + dz * bfz
local clx = math.clamp(lx, -hx, hx)
local clz = math.clamp(lz, -hz, hz)
local dlx = lx - clx
local dlz = lz - clz
local dist2 = dlx * dlx + dlz * dlz
if dist2 >= rad * rad then
obb_pen_out = 0
obb_nx_out = 0
obb_nz_out = 0
return 0
end
local pen = 0
local lnx = 0
local lnz = 0
if dist2 > 0.00001 then
local dist = math.sqrt(dist2)
pen = rad - dist
lnx = dlx / dist
lnz = dlz / dist
else
local ox = hx - math.abs(lx)
local oz = hz - math.abs(lz)
if ox < oz then
pen = ox + rad
if lx >= 0 then lnx = 1 else lnx = -1 end
lnz = 0
else
pen = oz + rad
lnx = 0
if lz >= 0 then lnz = 1 else lnz = -1 end
end
end
obb_pen_out = pen
obb_nx_out = lnx * brx + lnz * bfx
obb_nz_out = lnx * brz + lnz * bfz
return pen
end
function resolve_world_collisions(px, py, pz, vx, vz, fx, fz)
col_out_x = px
col_out_z = pz
col_hit = 0
col_nx = 0
col_nz = 0
col_max_vn = 0
local hcx = road_center_x(col_out_z)
local hyaw = road_yaw_at(col_out_z)
local hcos = math.cos(hyaw)
local signed_perp = (col_out_x - hcx) * hcos
local abs_perp = math.abs(signed_perp)
local hw_wall_half = HIGHWAY_MODEL_WIDTH * 0.5 + CAR_COL_RADIUS
if abs_perp < hw_wall_half then
local hw_deck_y = road_height_at_z(col_out_z)
if py < hw_deck_y - ROAD_EMBANKMENT_MAX_STEP then
local out_sign = 1
if signed_perp < 0 then out_sign = -1 end
local wnx = out_sign * hcos
local wnz = -out_sign * math.sin(hyaw)
local pen = hw_wall_half - abs_perp
col_out_x = col_out_x + wnx * (pen + 0.02)
col_out_z = col_out_z + wnz * (pen + 0.02)
local vn = -(vx * wnx + vz * wnz)
col_hit = 1
col_nx = wnx
col_nz = wnz
col_max_vn = vn
end
end
if abs_perp < 5.0 and col_hit == 0 then
return
end
for k = 1, ACTIVE_NEIGHS do
if col_out_x >= neigh_min_x[k] and col_out_x <= neigh_max_x[k] and col_out_z >= neigh_min_z[k] and col_out_z <= neigh_max_z[k] then
local cnt = neigh_col_count[k]
local cxt = neigh_col_x[k]
local czt = neigh_col_z[k]
local cymint = neigh_col_ymin[k]
local cymaxt = neigh_col_ymax[k]
local chxt = neigh_col_hx[k]
local chzt = neigh_col_hz[k]
local cfxt = neigh_col_fx[k]
local cfzt = neigh_col_fz[k]
local crxt = neigh_col_rx[k]
local crzt = neigh_col_rz[k]
for c = 1, cnt do
local bx = cxt[c]
local bz = czt[c]
local hx = chxt[c]
local hz = chzt[c]
local broad = hx + hz + 4.0
if math.abs(col_out_x - bx) < broad and math.abs(col_out_z - bz) < broad then
if py < cymaxt[c] - 0.15 and py + 1.28 > cymint[c] then
local bfx = cfxt[c]
local bfz = cfzt[c]
local brx = crxt[c]
local brz = crzt[c]
for sp = -1, 1 do
local sx = col_out_x + fx * (sp * 1.15)
local sz = col_out_z + fz * (sp * 1.15)
local pen = test_sphere_obb(sx, sz, CAR_COL_RADIUS, bx, bz, hx, hz, bfx, bfz, brx, brz)
if pen > 0 then
local wnx = obb_nx_out
local wnz = obb_nz_out
col_out_x = col_out_x + wnx * (pen + 0.015)
col_out_z = col_out_z + wnz * (pen + 0.015)
local vn = -(vx * wnx + vz * wnz)
if col_hit == 0 or vn > col_max_vn then
col_hit = 1
col_nx = wnx
col_nz = wnz
col_max_vn = vn
end
end
end
end
end
end
end
end
for k = 1, ACTIVE_NEIGHS do
if col_out_x >= neigh_min_x[k] and col_out_x <= neigh_max_x[k] and col_out_z >= neigh_min_z[k] and col_out_z <= neigh_max_z[k] then
local vcnt = neigh_vseg_count[k]
local cxt = neigh_vseg_cx[k]
local czt = neigh_vseg_cz[k]
local uxt = neigh_vseg_ux[k]
local uzt = neigh_vseg_uz[k]
local tyt = neigh_vseg_top_y[k]
local slt = neigh_vseg_slope[k]
for j = 1, vcnt do
local sx = cxt[j]
local sz = czt[j]
if math.abs(col_out_x - sx) < 11.5 and math.abs(col_out_z - sz) < 11.5 then
local ux = uxt[j]
local uz = uzt[j]
local srx = -uz
local srz = ux
local dx = col_out_x - sx
local dz = col_out_z - sz
local along = dx * ux + dz * uz
local seg_deck_y = tyt[j] + math.clamp(along, -5.7, 5.7) * slt[j]
if py < seg_deck_y - ROAD_EMBANKMENT_MAX_STEP then
local pen = test_sphere_obb(col_out_x, col_out_z, CAR_COL_RADIUS, sx, sz, SIDE_ROAD_HALF, 5.7, ux, uz, srx, srz)
if pen > 0 then
local wnx = obb_nx_out
local wnz = obb_nz_out
col_out_x = col_out_x + wnx * (pen + 0.02)
col_out_z = col_out_z + wnz * (pen + 0.02)
local vn = -(vx * wnx + vz * wnz)
if col_hit == 0 or vn > col_max_vn then
col_hit = 1
col_nx = wnx
col_nz = wnz
col_max_vn = vn
end
end
end
end
end
end
end
for k = 1, ACTIVE_GAS do
if math.abs(col_out_x - gas_x[k]) < 22.0 and math.abs(col_out_z - gas_z[k]) < 22.0 then
local gx = gas_x[k]
local gy = gas_y[k]
local gz = gas_z[k]
local gfx = gas_fx[k]
local gfz = gas_fz[k]
local grx = gas_rx[k]
local grz = gas_rz[k]
for bi = 1, 8 do
local b = GAS_COL_BOXES[bi]
if py < gy + b[5] - 0.15 and py + 1.28 > gy then
local bx = gx + grx * b[1] + gfx * b[2]
local bz = gz + grz * b[1] + gfz * b[2]
local hx = b[3]
local hz = b[4]
for sp = -1, 1 do
local sx = col_out_x + fx * (sp * 1.15)
local sz = col_out_z + fz * (sp * 1.15)
local pen = test_sphere_obb(sx, sz, CAR_COL_RADIUS, bx, bz, hx, hz, gfx, gfz, grx, grz)
if pen > 0 then
local wnx = obb_nx_out
local wnz = obb_nz_out
col_out_x = col_out_x + wnx * (pen + 0.015)
col_out_z = col_out_z + wnz * (pen + 0.015)
local vn = -(vx * wnx + vz * wnz)
if col_hit == 0 or vn > col_max_vn then
col_hit = 1
col_nx = wnx
col_nz = wnz
col_max_vn = vn
end
end
end
end
end
end
end
end
function step_car(dt, throttle, brake, steer, handbrake, boost)
local ex = entity.get(0, 0)
local ey = entity.get(0, 1)
local ez = entity.get(0, 2)
if math.abs(ex - car_x) < 4.0 and math.abs(ez - car_z) < 4.0 then
car_x = ex
car_y = ey
car_z = ez
end
if crash_cooldown > 0 then
crash_cooldown = math.max(0.0, crash_cooldown - dt)
end
update_road_around(car_z, false)
if math.abs(car_z - neigh_last_check_z) > 15.0 then
neigh_last_check_z = car_z
update_neighborhoods_around(car_z, false)
end
if math.abs(car_z - gas_last_check_z) > 25.0 then
gas_last_check_z = car_z
update_gas_stations_around(car_z, false)
end
update_car_fuel(dt, throttle, boost)
if car_fuel <= 0 then
boost = 0
end
local fx = math.sin(car_yaw)
local fz = math.cos(car_yaw)
local rx = fz
local rz = -fx
local fwd_vel = car_vx * fx + car_vz * fz
local lat_vel = car_vx * rx + car_vz * rz
if math.abs(car_x - last_eval_x) > 0.25 or math.abs(car_z - last_eval_z) > 0.25 then
eval_surface_at(car_x, car_z, fx, fz, rx, rz)
last_eval_x = car_x
last_eval_z = car_z
last_eval_y = surf_y_out
last_eval_pitch = surf_pitch_out
last_eval_roll = surf_roll_out
last_eval_on_road = surf_on_road_out
end
local wheel_ground = last_eval_y
local terrain_pitch = last_eval_pitch
local terrain_roll = last_eval_roll
car_on_road = last_eval_on_road
local slope_sin = math.sin(terrain_pitch)
local side_slope_sin = math.sin(terrain_roll)
local grounded = (car_y <= wheel_ground + 0.35)
local wheels = 0
if grounded then
local body_fl = car_y + math.sin(car_pitch) * 1.35 + math.sin(car_roll) * 0.85
local body_fr = car_y + math.sin(car_pitch) * 1.35 - math.sin(car_roll) * 0.85
local body_rl = car_y - math.sin(car_pitch) * 1.35 + math.sin(car_roll) * 0.85
local body_rr = car_y - math.sin(car_pitch) * 1.35 - math.sin(car_roll) * 0.85
local g_fl = wheel_ground + math.sin(terrain_pitch) * 1.35 + math.sin(terrain_roll) * 0.85
local g_fr = wheel_ground + math.sin(terrain_pitch) * 1.35 - math.sin(terrain_roll) * 0.85
local g_rl = wheel_ground - math.sin(terrain_pitch) * 1.35 + math.sin(terrain_roll) * 0.85
local g_rr = wheel_ground - math.sin(terrain_pitch) * 1.35 - math.sin(terrain_roll) * 0.85
if body_fl <= g_fl + 0.45 then wheels = wheels + 1 end
if body_fr <= g_fr + 0.45 then wheels = wheels + 1 end
if body_rl <= g_rl + 0.45 then wheels = wheels + 1 end
if body_rr <= g_rr + 0.45 then wheels = wheels + 1 end
if wheels == 0 then wheels = 4 end
end
car_wheels_grounded = wheels
if grounded then
car_grounded = 1
else
car_grounded = 0
end
local max_speed = MAX_SPEED_MPS
local active_gear = math.clamp(car_gear, 1, 6)
local accel = GEAR_ACCEL[active_gear]
local surface_grip = 10.5
local terrain_friction = 0.03
local aero_drag = 0.00025
local coast_friction = 1.4
if boost > 0 then
accel = accel + 3.5
end
if shift_timer > 0 then
shift_timer = math.max(0.0, shift_timer - dt)
end
local uphill_ratio = 0
if terrain_pitch > 0 then
uphill_ratio = math.clamp(terrain_pitch / 55.0, 0, 1)
end
local effective_max_speed = max_speed * (1.0 - 0.82 * uphill_ratio)
if car_fuel <= 0 then
effective_max_speed = math.min(effective_max_speed, FUEL_LIMP_MPH * MPH_TO_MPS)
end
if grounded then
fwd_vel = fwd_vel * (1 - math.min(1, terrain_friction * dt))
fwd_vel = fwd_vel - aero_drag * fwd_vel * math.abs(fwd_vel) * dt
if terrain_pitch >= 55.0 then
if throttle > 0 then
fwd_vel = math.min(0, fwd_vel)
fwd_vel = fwd_vel * (1 - math.min(1, 18.0 * dt))
if math.abs(fwd_vel) < 0.35 then
fwd_vel = 0
end
lat_vel = lat_vel * (1 - math.min(1, 18.0 * dt))
else
fwd_vel = fwd_vel - 22.0 * slope_sin * dt
lat_vel = lat_vel + 8.5 * side_slope_sin * dt
end
else
fwd_vel = fwd_vel - 19.5 * slope_sin * dt
lat_vel = lat_vel + 8.5 * side_slope_sin * dt
if throttle > 0 and shift_timer <= 0 then
local rpm_norm = math.clamp((car_rpm - 1000.0) / 5000.0, 0.0, 1.0)
local torque_curve = 0.86 + 0.24 * math.sin(rpm_norm * 180.0)
local gear_cap_mps = GEAR_MAX_MPH[active_gear] * MPH_TO_MPS
local rev_limit_scale = 1.0
if active_gear == 6 and fwd_vel > effective_max_speed * 0.92 then
rev_limit_scale = math.clamp((effective_max_speed - fwd_vel) / math.max(1.0, effective_max_speed * 0.08), 0.0, 1.0)
elseif fwd_vel > gear_cap_mps then
rev_limit_scale = 0.0
end
local uphill_power_scale = 1.0 - 0.55 * uphill_ratio
local net_drive = accel * torque_curve * rev_limit_scale * uphill_power_scale + 19.5 * math.max(0, slope_sin) * (1.0 - uphill_ratio)
fwd_vel = fwd_vel + net_drive * throttle * dt
end
end
if brake > 0 then
if fwd_vel > 0.4 then
fwd_vel = fwd_vel - 30 * brake * dt
else
fwd_vel = fwd_vel - 11 * brake * dt
end
end
if handbrake > 0 then
local hb_drag = 1 - math.min(1, 2.8 * dt)
fwd_vel = fwd_vel * hb_drag
elseif throttle == 0 and brake == 0 then
local coast_drag = 1 - math.min(1, coast_friction * dt)
fwd_vel = fwd_vel * coast_drag
if math.abs(fwd_vel) < 0.12 and math.abs(slope_sin) < 0.04 then
fwd_vel = 0
end
end
if terrain_pitch > 0 and terrain_pitch < 55.0 and fwd_vel > effective_max_speed then
fwd_vel = fwd_vel - (fwd_vel - effective_max_speed) * math.min(1, 6.0 * dt)
end
else
local air_drag = 1 - math.min(1, 0.22 * dt)
fwd_vel = fwd_vel * air_drag
end
fwd_vel = math.clamp(fwd_vel, -15, max_speed)
local long_accel = (fwd_vel - prev_fwd_vel) / math.max(0.001, dt)
prev_fwd_vel = fwd_vel
local steer_rate = 6.5
if steer == 0 then
steer_rate = 9.5
end
steer_cur = steer_cur + (steer - steer_cur) * math.min(1, steer_rate * dt)
local speed_abs = math.abs(fwd_vel)
local eff_steer_deg = WHEEL_STEER_DEG / (1.0 + speed_abs * 0.045 + speed_abs * speed_abs * 0.0022)
local delta_deg = steer_cur * eff_steer_deg
if grounded then
if speed_abs < 0.25 then
car_yaw_rate = 0
lat_vel = lat_vel * (1 - math.min(1, 14.0 * dt))
else
local lf = WHEEL_OZ
local lr = WHEEL_OZ
local cos_d = math.cos(delta_deg)
local sin_d = math.sin(delta_deg)
local grip_ramp = math.min(1.0, speed_abs / 3.5)
local cf = 16.0 * grip_ramp
local cr = 24.0 * grip_ramp
local mu_f = 11.5
local mu_r = 16.5
if car_on_road == 0 then
cf = cf * 0.72
cr = cr * 0.78
mu_f = 8.0
mu_r = 11.5
elseif car_on_road == 2 then
cf = cf * 0.88
cr = cr * 0.92
mu_f = 10.0
mu_r = 13.5
end
if handbrake > 0 then
cr = 4.2 * grip_ramp
mu_r = 4.0
end
local max_yaw_rate = (mu_r * 0.88) / math.max(6.0, speed_abs)
local target_yaw_rate = math.clamp((fwd_vel * sin_d) / (lf + lr), -max_yaw_rate, max_yaw_rate)
local sub_dt = dt * 0.25
local esc_gain = 0.0
local esc_yr_k = 0.0
local esc_lat_k = 1.0
if handbrake == 0 then
esc_gain = math.clamp((speed_abs - 8.0) / 12.0, 0.0, 1.0)
if esc_gain > 0 then
esc_yr_k = math.min(1.0, 12.0 * esc_gain * sub_dt)
esc_lat_k = 1.0 - math.min(0.6, 8.0 * esc_gain * sub_dt)
end
end
for sub = 1, 4 do
local slip_f = (lat_vel + car_yaw_rate * lf) * cos_d - fwd_vel * sin_d
local slip_r = lat_vel - car_yaw_rate * lr
local ay_f = math.clamp(-cf * slip_f, -mu_f, mu_f)
local ay_r = math.clamp(-cr * slip_r, -mu_r, mu_r)
lat_vel = lat_vel + (ay_f + ay_r - car_yaw_rate * fwd_vel) * sub_dt
car_yaw_rate = car_yaw_rate + ((ay_f * lf - ay_r * lr) / 1.85) * sub_dt
if esc_gain > 0 then
car_yaw_rate = car_yaw_rate + (target_yaw_rate - car_yaw_rate) * esc_yr_k
lat_vel = lat_vel * esc_lat_k
car_yaw_rate = math.clamp(car_yaw_rate, -max_yaw_rate, max_yaw_rate)
end
car_yaw = car_yaw + (car_yaw_rate * 57.29578) * sub_dt
end
end
else
car_yaw_rate = car_yaw_rate * (1 - math.min(1, 1.5 * dt))
car_yaw = car_yaw + (car_yaw_rate * 57.29578 + steer_cur * 18.0) * dt
lat_vel = lat_vel * (1 - math.min(1, 0.4 * dt))
end
local target_susp_pitch = math.clamp(long_accel * 0.14, -2.5, 2.5)
local centripetal = car_yaw_rate * fwd_vel
local target_susp_roll = math.clamp(centripetal * 0.35, -4.0, 4.0)
if not grounded then
target_susp_pitch = 0
target_susp_roll = 0
end
susp_pitch = susp_pitch + (target_susp_pitch - susp_pitch) * math.min(1, 10.0 * dt)
susp_roll = susp_roll + (target_susp_roll - susp_roll) * math.min(1, 10.0 * dt)
local nfx = math.sin(car_yaw)
local nfz = math.cos(car_yaw)
local nrx = nfz
local nrz = -nfx
car_vx = nfx * fwd_vel + nrx * lat_vel
car_vz = nfz * fwd_vel + nrz * lat_vel
local pre_col_speed_mph = math.sqrt(car_vx * car_vx + car_vz * car_vz) * MPS_TO_MPH
local next_x = car_x + car_vx * dt
local next_z = car_z + car_vz * dt
resolve_world_collisions(next_x, car_y, next_z, car_vx, car_vz, nfx, nfz)
next_x = col_out_x
next_z = col_out_z
if col_hit == 1 then
local vn = -(car_vx * col_nx + car_vz * col_nz)
if vn > 0 then
car_vx = car_vx + 1.22 * vn * col_nx
car_vz = car_vz + 1.22 * vn * col_nz
local damp = 0.78
if vn > 10.0 then
damp = 0.62
end
car_vx = car_vx * damp
car_vz = car_vz * damp
fwd_vel = car_vx * nfx + car_vz * nfz
lat_vel = car_vx * nrx + car_vz * nrz
local jolt = math.clamp(vn * 0.25, 0.0, 2.5)
susp_pitch = math.clamp(susp_pitch - jolt, -3.0, 3.0)
end
if pre_col_speed_mph > CRASH_SPEED_MPH and col_max_vn > 1.5 and crash_cooldown <= 0 then
sound.at(CRASH_SOUND_SLOT, next_x, car_y, next_z, 80.0)
local crash_vol = math.clamp(0.85 + (pre_col_speed_mph - CRASH_SPEED_MPH) / 60.0 * 0.55, 0.85, 1.4)
play_sound(CRASH_SOUND_SLOT, crash_vol, 0, false)
crash_cooldown = 0.55
crash_count = crash_count + 1
last_crash_mph = pre_col_speed_mph
shader_crash_flash = 1.0
end
end
eval_surface_at(next_x, next_z, nfx, nfz, nrx, nrz)
local ground_y = surf_y_out
local rblend = surf_rblend_out
terrain_pitch = surf_pitch_out
terrain_roll = surf_roll_out
car_on_road = surf_on_road_out
last_eval_x = next_x
last_eval_z = next_z
last_eval_y = ground_y
last_eval_pitch = terrain_pitch
last_eval_roll = terrain_roll
last_eval_on_road = car_on_road
local new_slope_sin = math.sin(terrain_pitch)
if grounded then
local target_pitch = math.clamp(terrain_pitch + susp_pitch, -55, 55)
local target_roll = math.clamp(terrain_roll + susp_roll, -50, 50)
local align_speed = 8.5
if rblend > 0.5 then
align_speed = 12.0
end
local align_rate = math.min(1, align_speed * dt)
local next_pitch = car_pitch + (target_pitch - car_pitch) * align_rate
local next_roll = car_roll + (target_roll - car_roll) * align_rate
car_pitch_rate = (next_pitch - car_pitch) / math.max(0.001, dt)
car_roll_rate = (next_roll - car_roll) / math.max(0.001, dt)
car_pitch = next_pitch
car_roll = next_roll
else
local air_pitch_input = (throttle - brake) * 28.0
local air_roll_input = -steer_cur * 38.0
local vel_pitch = math.clamp(car_vy * 1.8, -35, 35)
local target_air_pitch = math.clamp(vel_pitch + air_pitch_input * 0.35, -45, 45)
car_pitch = car_pitch + (target_air_pitch - car_pitch) * math.min(1, 2.5 * dt) + air_pitch_input * dt
car_roll = car_roll + air_roll_input * dt - car_roll * math.min(1, 1.2 * dt)
car_pitch = math.clamp(car_pitch, -60, 60)
car_roll = math.clamp(car_roll, -60, 60)
end
local next_vy = car_vy - 25.0 * dt
local next_y = car_y + next_vy * dt
local terrain_vy = fwd_vel * new_slope_sin
if grounded and next_y > ground_y and (next_y - ground_y) < 0.75 and next_vy <= terrain_vy + 3.2 then
if rblend > 0.5 then
next_y = ground_y
else
next_y = car_y + (ground_y - car_y) * math.min(1, 26.0 * dt)
if next_y > ground_y + 0.08 then
next_y = ground_y + 0.08
end
end
next_vy = terrain_vy
elseif next_y <= ground_y then
if not grounded and next_vy < -3.0 then
susp_pitch = math.clamp(susp_pitch - math.abs(next_vy) * 0.25, -3.0, 3.0)
end
next_y = ground_y
if next_vy < terrain_vy then
next_vy = terrain_vy
end
grounded = true
car_grounded = 1
end
local eff_vy = (next_y - car_y) / math.max(0.001, dt)
car_x = next_x
car_y = next_y
car_z = next_z
car_vy = next_vy
car_fwd_speed = fwd_vel
car_lat_speed = lat_vel
car_speed = math.sqrt(car_vx * car_vx + car_vy * car_vy + car_vz * car_vz)
local hard_brake = grounded and (handbrake > 0 or (brake > 0 and fwd_vel > 6.0)) and math.abs(fwd_vel) > 5.0
if hard_brake then
local sv = math.clamp((math.abs(fwd_vel) - 5.0) / 18.0, 0.15, 0.75)
sound.at(10, car_x, car_y, car_z, ENGINE_SOUND_RANGE)
sound.pitch(10, math.clamp(0.85 + math.abs(fwd_vel) * 0.015, 0.85, 1.35))
set_sound_volume(10, sv)
skid_dist = skid_dist + math.abs(fwd_vel) * dt
if skid_dist >= 0.9 then
skid_dist = 0
for side = -1, 1, 2 do
local slot = SKID_BASE + skid_idx
skid_idx = (skid_idx + 1) % SKID_SLOTS
local sx = car_x - nfx * 1.35 + nrx * (0.82 * side)
local sz = car_z - nfz * 1.35 + nrz * (0.82 * side)
entity.spawn(slot, sx, car_y + 0.02, sz, 0.28, 0.03, 1.25, 0.07, 0.07, 0.08)
entity.solid(slot, 0)
entity.shadow(slot, 0)
entity.cast_shadow(slot, 0)
entity.yaw(slot, car_yaw)
entity.pitch(slot, car_pitch)
entity.roll(slot, car_roll)
entity.life(slot, 3.0)
end
end
else
set_sound_volume(10, 0.0)
end
update_gear_and_revs(dt, fwd_vel, throttle)
if col_hit == 1 then
entity.place(0, car_x, car_y, car_z)
end
entity.velocity(0, car_vx, eff_vy, car_vz)
entity.yaw(0, car_yaw)
entity.pitch(0, car_pitch)
entity.roll(0, car_roll)
if car_body >= 0 then
local cur_step = physics3d.stats(5)
if cur_step ~= last_phys_step then
last_phys_step = cur_step
local bx = body3d.get(car_body, 0)
local by = body3d.get(car_body, 1) - CAR_BODY_HALF_H
local bz = body3d.get(car_body, 2)
local dx_b = car_x - bx
local dy_b = car_y - by
local dz_b = car_z - bz
if dx_b * dx_b + dy_b * dy_b + dz_b * dz_b > 2.25 then
body3d.place(car_body, car_x, car_y + CAR_BODY_HALF_H, car_z, car_yaw, car_pitch, car_roll)
end
elseif col_hit == 1 then
body3d.place(car_body, car_x, car_y + CAR_BODY_HALF_H, car_z, car_yaw, car_pitch, car_roll)
end
body3d.velocity(car_body, car_vx, eff_vy, car_vz)
body3d.angular(car_body, 0, 0, 0)
end
update_wheel_visuals(dt, fwd_vel)
shader_boost_amt = shader_boost_amt + (boost - shader_boost_amt) * math.min(1.0, 6.0 * dt)
shader_crash_flash = math.max(0.0, shader_crash_flash - dt * 2.8)
update_shader_params()
if math.abs(car_x - last_px) >= 8 or math.abs(car_z - last_pz) >= 8 then
last_px = car_x
last_pz = car_z
player.teleport(car_x, car_y + 1, car_z)
end
end
ctrl_throttle = 0
ctrl_brake = 0
ctrl_steer = 0
function wrap_deg(a)
while a > 180 do a = a - 360 end
while a < -180 do a = a + 360 end
return a
end
function update_camera_orbit(dt, driving)
local yaw_diff = wrap_deg(car_yaw - cam_follow_yaw)
cam_follow_yaw = cam_follow_yaw + yaw_diff * math.min(1, 4.2 * dt)
return player.get(9)
end
function update(dt)
if key_pressed("F") then
if shader_mode < 0 then
shader_mode = 0
elseif shader_mode + 1 < SHADER_COUNT then
shader_mode = shader_mode + 1
else
shader_mode = -1
end
apply_shader_mode()
end
if key_pressed("R") then
reset_car()
return
end
local throttle = 0
local brake = 0
if key_down("W") or key_down("up") then throttle = 1 end
if key_down("S") or key_down("down") then brake = 1 end
local steer = 0
if key_down("A") or key_down("left") then steer = steer + 1 end
if key_down("D") or key_down("right") then steer = steer - 1 end
local handbrake = 0
if key_down("space") then handbrake = 1 end
local boost = 0
if key_down("shift") then boost = 1 end
local driving = (throttle > 0 or brake > 0 or steer ~= 0 or boost > 0 or math.abs(car_fwd_speed) > 0.8)
update_camera_orbit(dt, driving)
step_car(dt, throttle, brake, steer, handbrake, boost)
update_gauge_needles()
end
GAUGE_R = 46.0
GAUGE_SLICES = 9
GAUGE_SLICE_H = (GAUGE_R * 2.0) / GAUGE_SLICES
GAUGE_SLICE_DY = {}
GAUGE_SLICE_HW = {}
GAUGE_TICKS = 8
GAUGE_TICK_OX = {}
GAUGE_TICK_OY = {}
function init_gauge_geometry()
for i = 0, GAUGE_SLICES - 1 do
local dy = (-GAUGE_R + (i + 0.5) * GAUGE_SLICE_H)
GAUGE_SLICE_DY[i + 1] = -GAUGE_R + i * GAUGE_SLICE_H
GAUGE_SLICE_HW[i + 1] = math.sqrt(math.max(0.0, GAUGE_R * GAUGE_R - dy * dy))
end
for i = 0, GAUGE_TICKS do
local ang = 210.0 - (i / GAUGE_TICKS) * 240.0
GAUGE_TICK_OX[i + 1] = math.cos(ang) * (GAUGE_R - 6.0)
GAUGE_TICK_OY[i + 1] = math.sin(ang) * (GAUGE_R - 6.0)
end
end
gauge_mph_cos = -0.866
gauge_mph_sin = -0.5
gauge_rpm_cos = -0.866
gauge_rpm_sin = -0.5
function update_gauge_needles()
local mph = car_speed * MPS_TO_MPH
local mf = math.clamp(mph / 110.0, 0.0, 1.0)
local mang = 210.0 - mf * 240.0
gauge_mph_cos = math.cos(mang)
gauge_mph_sin = math.sin(mang)
local rf = math.clamp(car_rpm / 7000.0, 0.0, 1.0)
local rang = 210.0 - rf * 240.0
gauge_rpm_cos = math.cos(rang)
gauge_rpm_sin = math.sin(rang)
end
function draw()
local mph = math.floor(car_speed * MPS_TO_MPH + 0.5)
local rpm_disp = math.floor(car_rpm + 0.5)
-- Left gauge: MPH Speedometer (center 60, 58)
local scx = 60
local scy = 58
for i = 1, GAUGE_SLICES do
local hw = GAUGE_SLICE_HW[i]
if hw > 1.0 then
ui.rect(scx - hw, scy + GAUGE_SLICE_DY[i], hw * 2.0, GAUGE_SLICE_H + 0.5, 0.05, 0.06, 0.08, 0.78)
end
end
for i = 1, GAUGE_TICKS + 1 do
ui.rect(scx + GAUGE_TICK_OX[i] - 1.5, scy + GAUGE_TICK_OY[i] - 1.5, 3.0, 3.0, 0.85, 0.88, 0.92, 0.95)
end
for s = 1, 6 do
local dist = (GAUGE_R - 9.0) * (s / 6.0)
ui.rect(scx + gauge_mph_cos * dist - 1.5, scy + gauge_mph_sin * dist - 1.5, 3.0, 3.0, 1.0, 0.28, 0.18, 1.0)
end
ui.rect(scx - 3.5, scy - 3.5, 7.0, 7.0, 0.82, 0.84, 0.88, 1.0)
ui.number(scx - 14, scy - GAUGE_R + 15, 1.0, 1, 1, 1, 1, mph)
ui.text(scx - 10, scy - GAUGE_R + 5, 0.7, 0.72, 0.76, 0.82, 1, "MPH")
-- Right gauge: RPM Tachometer (center 164, 58)
local rcx = 164
local rcy = 58
for i = 1, GAUGE_SLICES do
local hw = GAUGE_SLICE_HW[i]
if hw > 1.0 then
ui.rect(rcx - hw, rcy + GAUGE_SLICE_DY[i], hw * 2.0, GAUGE_SLICE_H + 0.5, 0.05, 0.06, 0.08, 0.78)
end
end
for i = 1, GAUGE_TICKS + 1 do
if i >= 7 then
ui.rect(rcx + GAUGE_TICK_OX[i] - 1.5, rcy + GAUGE_TICK_OY[i] - 1.5, 3.5, 3.5, 0.95, 0.22, 0.20, 1.0)
else
ui.rect(rcx + GAUGE_TICK_OX[i] - 1.5, rcy + GAUGE_TICK_OY[i] - 1.5, 3.0, 3.0, 0.85, 0.88, 0.92, 0.95)
end
end
for s = 1, 6 do
local dist = (GAUGE_R - 9.0) * (s / 6.0)
ui.rect(rcx + gauge_rpm_cos * dist - 1.5, rcy + gauge_rpm_sin * dist - 1.5, 3.0, 3.0, 1.0, 0.28, 0.18, 1.0)
end
ui.rect(rcx - 3.5, rcy - 3.5, 7.0, 7.0, 0.82, 0.84, 0.88, 1.0)
ui.number(rcx - 16, rcy - GAUGE_R + 15, 1.0, 1, 1, 1, 1, rpm_disp)
ui.text(rcx - 10, rcy - GAUGE_R + 5, 0.7, 0.72, 0.76, 0.82, 1, "RPM")
end
function test_hills_and_car_physics()
start()
local h0 = terrain.height(0, 0)
local h1 = terrain.height(40, 40)
local h2 = terrain.height(-35, 25)
assert(h0 ~= h1 or h0 ~= h2, "Expected hilly terrain with varying heights")
local spawn_mat = terrain.material(math.floor(car_x + 0.5), math.floor(car_z + 0.5))
assert(spawn_mat == 0, "Terrain should remain natural grass (material 0), not painted/sculpted")
assert(car_on_road == 1, "Car should always spawn on the procedural road surface")
local spawn_yaw = road_yaw_at(0)
local spawn_rx = math.cos(spawn_yaw)
local spawn_rz = -math.sin(spawn_yaw)
local spawn_lat = (car_x - road_center_x(0)) * spawn_rx + car_z * spawn_rz
assert(math.abs(spawn_lat - HIGHWAY_SPAWN_LANE) < 0.05, "Car should spawn in forward right carriageway (lat=" .. spawn_lat .. ")")
assert(math.abs(car_yaw - spawn_yaw) < 0.01, "Car yaw should align with road heading at spawn")
local seg0_x = entity.get(1, 0)
local seg0_y = entity.get(1, 1)
local seg0_z = entity.get(1, 2)
assert(math.abs(seg0_x - road_center_x(0)) < 0.01, "Road segment 0 X should match centerline")
assert(math.abs(seg0_z) < 0.01, "Road segment 0 Z should be at 0")
assert(seg0_y + 1.15 > terrain.height(seg0_x, seg0_z), "Road segment top should sit just above terrain")
local spawn_x = car_x
local spawn_z = car_z
local max_abs_pitch = math.abs(car_pitch)
local max_abs_roll = math.abs(car_roll)
for i = 1, 28 do
local target_yaw = road_yaw_at(car_z)
local steer_cmd = math.clamp((target_yaw - car_yaw) * 0.1, -1, 1)
step_car(1 / 35, 1, 0, steer_cmd, 0, 0)
entity.place(0, car_x, car_y, car_z)
if math.abs(car_pitch) > max_abs_pitch then
max_abs_pitch = math.abs(car_pitch)
end
if math.abs(car_roll) > max_abs_roll then
max_abs_roll = math.abs(car_roll)
end
end
local drove = math.sqrt((car_x - spawn_x) * (car_x - spawn_x) + (car_z - spawn_z) * (car_z - spawn_z))
assert(drove > 1.5, "Car should drive forward along the road (drove=" .. drove .. ")")
assert(car_speed > 2.5 and car_speed < 10.0, "Car speed should increase under slower, realistic 1st-gear acceleration")
assert(car_y >= terrain.height(car_x, car_z) - 0.05, "Car should stay on or above terrain")
local spd_before_coast = car_speed
for i = 1, 10 do
step_car(1 / 60, 0, 0, 0, 0, 0)
entity.place(0, car_x, car_y, car_z)
end
assert(car_speed < spd_before_coast, "Terrain friction should decelerate the car when coasting")
local yaw_before = car_yaw
for i = 1, 18 do
step_car(1 / 60, 1, 0, 1, 0, 0)
entity.place(0, car_x, car_y, car_z)
if math.abs(car_pitch) > max_abs_pitch then
max_abs_pitch = math.abs(car_pitch)
end
if math.abs(car_roll) > max_abs_roll then
max_abs_roll = math.abs(car_roll)
end
end
assert(car_yaw > yaw_before, "Steering left should increase yaw")
assert(max_abs_pitch > 0.5, "Car should pitch up/down with the terrain hills and acceleration")
assert(max_abs_roll > 0.5, "Car should roll with lateral terrain slope and cornering weight transfer")
terrain.ramp(-18, -2, 4, -18, 2, 12, 6)
car_x = -18
car_z = 0
car_y = terrain.height(-18, 0)
car_vx = 0
car_vy = 0
car_vz = 0
car_yaw = 0
last_px = car_x
last_pz = car_z
entity.place(0, car_x, car_y, car_z)
for i = 1, 6 do
step_car(1 / 60, 1, 0, 0, 0, 0)
entity.place(0, car_x, car_y, car_z)
end
assert(math.abs(car_fwd_speed) < 0.01, "At >=55 deg uphill, pressing forward should hold the car still")
for i = 1, 6 do
step_car(1 / 60, 0, 0, 0, 0, 0)
entity.place(0, car_x, car_y, car_z)
end
assert(car_fwd_speed < -0.3, "At >=55 deg uphill, releasing forward should roll the car backwards down the hill")
terrain.restore(-28, -10, -8, 10)
place_car_on_road(0)
local spin_before = wheel_spin
steer_cur = 1
update_wheel_visuals(1 / 60, 0)
assert(math.abs(steer_cur * WHEEL_STEER_DEG - 34.0) < 0.01, "Stationary steering should aim front wheels")
update_wheel_visuals(1 / 30, 10.0)
assert(wheel_spin > spin_before, "Moving forward should spin wheels forward with road speed")
local spd0 = car_fwd_speed
step_car(1 / 60, 0, 0, 1, 0, 0)
entity.place(0, car_x, car_y, car_z)
assert(math.abs(car_fwd_speed - spd0) < 0.05, "Steer alone must not add forward drive")
cam_follow_yaw = car_yaw - 20
cam_pull_accum_yaw = 0
for i = 1, 15 do
update_camera_orbit(1 / 60, true)
end
assert(math.abs(wrap_deg(car_yaw - cam_follow_yaw)) < 18 and math.abs(wrap_deg(car_yaw - cam_follow_yaw)) > 1, "Camera follow yaw should lag behind car_yaw and catch up smoothly")
car_gear = 1
car_rpm = 1000
shift_timer = 0
update_gear_and_revs(1 / 60, 0, 0)
assert(car_gear == 1 and car_rpm >= 1000 and car_rpm <= 1050, "Idle should be 1st gear at ~1000 RPM")
update_gear_and_revs(1 / 60, 22.5 * MPH_TO_MPS, 1)
assert(car_gear == 2 and shift_timer > 0, "Should upshift to 2nd at 22 mph with shift hiccup")
local rpm_after_shift = car_rpm
for i = 1, 30 do
update_gear_and_revs(1 / 60, 22.5 * MPH_TO_MPS, 1)
end
assert(car_rpm < 4000, "RPM should drop down into 2nd gear range after upshift so the RPM cycle repeats")
update_gear_and_revs(1 / 60, 18.0 * MPH_TO_MPS, 1)
assert(car_gear == 2, "2nd gear should hold down to 17 mph")
shift_timer = 0
update_gear_and_revs(1 / 60, 16.0 * MPH_TO_MPS, 0)
assert(car_gear == 1, "Should downshift to 1st below 17 mph")
car_gear = 2
shift_timer = 0
update_gear_and_revs(1 / 60, 40.5 * MPH_TO_MPS, 1)
assert(car_gear == 3, "Should upshift to 3rd at 40 mph")
shift_timer = 0
update_gear_and_revs(1 / 60, 58.5 * MPH_TO_MPS, 1)
assert(car_gear == 4, "Should upshift to 4th at 58 mph")
shift_timer = 0
update_gear_and_revs(1 / 60, 76.5 * MPH_TO_MPS, 1)
assert(car_gear == 5, "Should upshift to 5th at 76 mph")
shift_timer = 0
update_gear_and_revs(1 / 60, 92.5 * MPH_TO_MPS, 1)
assert(car_gear == 6, "Should upshift to 6th at 92 mph")
assert(car_rpm >= 1000 and car_rpm <= 6000, "RPM should remain within 1000..6000")
print("road_spawn_mat=" .. spawn_mat .. " car=(" .. car_x .. "," .. car_y .. "," .. car_z .. ") speed=" .. car_speed .. " yaw=" .. car_yaw .. " max_pitch=" .. max_abs_pitch .. " max_roll=" .. max_abs_roll)
end
function test_gearbox_acceleration()
start()
place_car_on_road(0)
local dt = 0.08
local time_to_60 = 0
local time_to_100 = 0
local max_gear_seen = 1
for i = 1, 380 do
local mph_now = car_fwd_speed * MPS_TO_MPH
if car_gear > max_gear_seen then
max_gear_seen = car_gear
end
if time_to_60 == 0 and mph_now >= 60.0 then
time_to_60 = i * dt
end
if time_to_100 == 0 and mph_now >= 100.0 then
time_to_100 = i * dt
end
if shift_timer > 0 then
shift_timer = math.max(0.0, shift_timer - dt)
car_fwd_speed = car_fwd_speed * (1 - 0.03 * dt) - 0.00025 * car_fwd_speed * car_fwd_speed * dt
else
local ag = math.clamp(car_gear, 1, 6)
local rpm_n = math.clamp((car_rpm - 1000.0) / 5000.0, 0.0, 1.0)
local tc = 0.86 + 0.24 * math.sin(rpm_n * 180.0)
local d = GEAR_ACCEL[ag] * tc
car_fwd_speed = car_fwd_speed * (1 - 0.03 * dt) - 0.00025 * car_fwd_speed * car_fwd_speed * dt + d * dt
car_fwd_speed = math.min(car_fwd_speed, MAX_SPEED_MPS)
end
car_speed = car_fwd_speed
update_gear_and_revs(dt, car_fwd_speed, 1)
end
local final_mph = car_fwd_speed * MPS_TO_MPH
assert(max_gear_seen == 6, "Car must progress through all 6 gears to reach top speed")
assert(time_to_60 > 5.0, "0-60 mph should take more than 5 seconds (got " .. time_to_60 .. "s)")
assert(time_to_100 > 15.0, "0-100 mph should take more than 15 seconds (got " .. time_to_100 .. "s)")
assert(final_mph >= 102.0 and final_mph <= 104.5, "Car should reach ~104 mph top speed in 6th gear (got " .. final_mph .. " mph)")
assert(wind_low_vol > 0.35 and wind_high_vol > 0.40, "Wind audio should scale up strongly at top speed")
update_wind_audio(0)
assert(wind_low_vol == 0 and wind_high_vol == 0, "Wind audio should be silent when stationary")
print("0-60s=" .. time_to_60 .. " 0-100s=" .. time_to_100 .. " top_mph=" .. final_mph .. " gear=" .. car_gear)
end
function test_highway_and_neighborhoods()
start()
local cy = road_yaw_at(0)
local cx = road_center_x(0)
local off_edge = road_surface_offset_at(cx + 7.0 / math.cos(cy), 0)
assert(math.abs(off_edge - ROAD_SURFACE_OFFSET) < 0.001, "4-lane highway should stay flat out to 7.0m half-width")
local stem_mid_x = (neigh_seg_ax[1][1] + neigh_seg_bx[1][1]) * 0.5
local stem_mid_z = (neigh_seg_az[1][1] + neigh_seg_bz[1][1]) * 0.5
local side_off = road_surface_offset_at(stem_mid_x, stem_mid_z)
assert(math.abs(side_off - ROAD_SURFACE_OFFSET) < 0.001, "Neighborhood stem road should be drivable")
local jz0 = neigh_jz[1]
local jx0 = road_center_x(jz0)
local jyaw0 = road_yaw_at(jz0)
local hrx0 = math.cos(jyaw0)
local hrz0 = -math.sin(jyaw0)
local side0 = 1
if (neigh_pool_nidx[1] - math.floor(neigh_pool_nidx[1] / 2) * 2) ~= 0 then
side0 = -1
end
local ax0 = neigh_seg_ax[1][1]
local az0 = neigh_seg_az[1][1]
local bx0 = neigh_seg_bx[1][1]
local bz0 = neigh_seg_bz[1][1]
local span0 = math.max(0.01, math.sqrt((bx0 - ax0) * (bx0 - ax0) + (bz0 - az0) * (bz0 - az0)))
local mid_perp = ((stem_mid_x - jx0) * side0 * hrx0 + (stem_mid_z - jz0) * side0 * hrz0)
local near_edge = mid_perp - SIDE_ROAD_SEG_LEN * 0.5
local want_near = HIGHWAY_MODEL_WIDTH * 0.5 - NEIGH_JOIN_OVERLAP
assert(math.abs(near_edge - want_near) < 0.12, "Stem near face should meet highway edge (near=" .. near_edge .. ")")
local sux = (bx0 - ax0) / span0
local suz = (bz0 - az0) / span0
local align = sux * side0 * hrx0 + suz * side0 * hrz0
assert(align > 0.98, "First stem segment should leave highway square (align=" .. align .. ")")
assert(neigh_seg_count[1] >= 24, "Neighborhood should have smooth curved street segments (got " .. neigh_seg_count[1] .. ")")
assert(neigh_col_count[1] >= 16, "Neighborhood should have more houses (got " .. neigh_col_count[1] .. ")")
local house_slot = NEIGH_SLOT_BASE + NEIGH_ROAD_SEGS
local hx = entity.get(house_slot, 0)
local hy = entity.get(house_slot, 1)
local hz = entity.get(house_slot, 2)
assert(hy > -10 and math.abs(hz - NEIGH_FIRST_Z) < 60, "Procedural house should be placed near neighborhood")
local mall_slot = house_slot + NEIGH_HOUSES
local my = entity.get(mall_slot, 1)
assert(my > -10, "Occasional shopping mall should spawn on neighborhood 0")
print("highway_edge_off=" .. off_edge .. " stem_off=" .. side_off .. " grid_segs=" .. neigh_seg_count[1] .. " cols=" .. neigh_col_count[1] .. " mall_y=" .. my)
end
function test_downhill_smoothness()
start()
place_car_on_road(0)
local start_yaw = road_yaw_at(0)
local start_spd = 26.0
car_vx = math.sin(start_yaw) * start_spd
car_vz = math.cos(start_yaw) * start_spd
local max_y_err = 0.0
local airborne_ticks = 0
local max_pitch_step = 0.0
local prev_p = car_pitch
for i = 1, 55 do
local ty = road_yaw_at(car_z)
local cx = road_center_x(car_z)
local lat_err = cx - car_x
local steer_cmd = math.clamp((wrap_deg(ty - car_yaw) + lat_err * 2.5) * 0.08, -1, 1)
last_px = car_x
last_pz = car_z
step_car(1 / 30, 0.4, 0, steer_cmd, 0, 0)
entity.place(0, car_x, car_y, car_z)
if car_grounded == 0 then
airborne_ticks = airborne_ticks + 1
end
local deck_y = road_height_at_z(car_z) + CAR_RIDE_CLEARANCE
local yerr = math.abs(car_y - deck_y)
if yerr > max_y_err then max_y_err = yerr end
local dp = math.abs(car_pitch - prev_p)
if dp > max_pitch_step then max_pitch_step = dp end
prev_p = car_pitch
end
assert(airborne_ticks == 0, "Car should never flicker airborne while driving fast along highway hills (got " .. airborne_ticks .. ")")
assert(max_y_err < 0.25, "Car should stay tightly flush with highway deck (max_y_err=" .. max_y_err .. ")")
assert(max_pitch_step < 3.5, "Car pitch should transition smoothly without downhill rocking (max_pitch_step=" .. max_pitch_step .. ")")
print("downhill_y_err=" .. max_y_err .. " pitch_step=" .. max_pitch_step .. " end_z=" .. car_z)
end
function test_side_road_and_road_embankment_collision()
start()
local s_cx = neigh_vseg_cx[1][1]
local s_cz = neigh_vseg_cz[1][1]
local s_top = neigh_vseg_top_y[1][1]
car_x = s_cx
car_z = s_cz
car_y = s_top + CAR_RIDE_CLEARANCE
last_px = car_x
last_pz = car_z
car_vx = 0
car_vy = 0
car_vz = 0
entity.place(0, car_x, car_y, car_z)
for i = 1, 6 do
step_car(1 / 60, 0, 0, 0, 0, 0)
entity.place(0, car_x, car_y, car_z)
end
assert(car_y >= s_top - 0.05, "Car on side road must stay ON TOP of side road deck (car_y=" .. car_y .. " s_top=" .. s_top .. ")")
assert(car_on_road == 1, "Car on side road should register as on-road")
local hw_z = 20.0
local hw_cx = road_center_x(hw_z)
local hw_deck = road_height_at_z(hw_z)
resolve_world_collisions(hw_cx + 2.0, hw_deck - 2.0, hw_z, -25.0, 0, -1, 0)
assert(col_hit == 1, "Trying to enter underneath a raised highway must register a solid collision")
local pushed_perp = math.abs(col_out_x - road_center_x(col_out_z)) * math.cos(road_yaw_at(col_out_z))
assert(pushed_perp >= HIGHWAY_MODEL_WIDTH * 0.5, "Car must be pushed outside raised highway embankment, never under it")
print("side_road_car_y=" .. car_y .. " s_top=" .. s_top .. " pushed_perp=" .. pushed_perp)
end
function test_steer_only_and_wheel_spin()
start()
place_car_on_road(0)
entity.place(0, car_x, car_y, car_z)
local yaw0 = car_yaw
for i = 1, 25 do
car_vx = 0
car_vy = 0
car_vz = 0
car_fwd_speed = 0
prev_fwd_vel = 0
step_car(1 / 60, 0, 0, 1, 0, 0)
entity.place(0, car_x, car_y, car_z)
end
assert(steer_cur > 0.9, "Holding left should set steer_cur toward 1")
assert(math.abs(car_yaw - yaw0) < 1.0, "With no forward speed, steer must not yaw the car")
local spin1 = wheel_spin
for i = 1, 20 do
step_car(1 / 60, 1, 0, 0, 0, 0)
entity.place(0, car_x, car_y, car_z)
end
assert(car_fwd_speed > 1.0, "Throttle alone should move the car forward")
assert(wheel_spin > spin1, "Wheel spin should advance forward with forward speed")
local yaw1 = car_yaw
for i = 1, 25 do
step_car(1 / 60, 1, 0, 1, 0, 0)
entity.place(0, car_x, car_y, car_z)
end
assert(car_yaw > yaw1, "Steering while moving should turn the car")
print("steer_only ok fwd=" .. car_fwd_speed .. " spin=" .. wheel_spin .. " steer=" .. steer_cur)
end
function test_building_collision_and_crash_sound()
start()
local hx = neigh_col_x[1][1]
local hz = neigh_col_z[1][1]
local h_fx = neigh_col_fx[1][1]
local h_fz = neigh_col_fz[1][1]
crash_count = 0
crash_cooldown = 0
car_x = hx + h_fx * 6.5
car_z = hz + h_fz * 6.5
car_y = terrain.height(car_x, car_z) + CAR_RIDE_CLEARANCE
last_px = car_x
last_pz = car_z
car_yaw = math.atan2(-h_fx, -h_fz)
local slow_mps = 28.0 * MPH_TO_MPS
car_vx = -h_fx * slow_mps
car_vz = -h_fz * slow_mps
car_vy = 0
entity.place(0, car_x, car_y, car_z)
for i = 1, 10 do
last_px = car_x
last_pz = car_z
step_car(1 / 30, 0, 0, 0, 0, 0)
entity.place(0, car_x, car_y, car_z)
end
local dist_to_house = math.sqrt((car_x - hx) * (car_x - hx) + (car_z - hz) * (car_z - hz))
assert(dist_to_house >= 3.0, "Car must collide solidly with house and never pass inside (dist=" .. dist_to_house .. ")")
assert(crash_count == 0, "Crashing below 45 mph must NOT play the >45 mph crash sound (got " .. crash_count .. ")")
crash_count = 0
crash_cooldown = 0
car_x = hx + h_fx * 6.5
car_z = hz + h_fz * 6.5
car_y = terrain.height(car_x, car_z) + CAR_RIDE_CLEARANCE
last_px = car_x
last_pz = car_z
car_yaw = math.atan2(-h_fx, -h_fz)
local fast_mps = 60.0 * MPH_TO_MPS
car_vx = -h_fx * fast_mps
car_vz = -h_fz * fast_mps
car_vy = 0
entity.place(0, car_x, car_y, car_z)
for i = 1, 8 do
last_px = car_x
last_pz = car_z
step_car(1 / 30, 0, 0, 0, 0, 0)
entity.place(0, car_x, car_y, car_z)
end
local dist_fast = math.sqrt((car_x - hx) * (car_x - hx) + (car_z - hz) * (car_z - hz))
assert(dist_fast >= 3.0, "Fast car must still be blocked outside house OBB (dist=" .. dist_fast .. ")")
assert(crash_count == 1, "Crashing into house above 45 mph must trigger crash sound once (got " .. crash_count .. ")")
assert(last_crash_mph > 45.0, "Recorded crash speed must exceed 45 mph (got " .. last_crash_mph .. ")")
local m_idx = neigh_col_count[1]
local mx = neigh_col_x[1][m_idx]
local mz = neigh_col_z[1][m_idx]
local m_fx = neigh_col_fx[1][m_idx]
local m_fz = neigh_col_fz[1][m_idx]
crash_count = 0
crash_cooldown = 0
car_x = mx + m_fx * 10.5
car_z = mz + m_fz * 10.5
car_y = terrain.height(car_x, car_z) + CAR_RIDE_CLEARANCE
last_px = car_x
last_pz = car_z
car_yaw = math.atan2(-m_fx, -m_fz)
car_vx = -m_fx * (55.0 * MPH_TO_MPS)
car_vz = -m_fz * (55.0 * MPH_TO_MPS)
car_vy = 0
entity.place(0, car_x, car_y, car_z)
for i = 1, 8 do
last_px = car_x
last_pz = car_z
step_car(1 / 30, 0, 0, 0, 0, 0)
entity.place(0, car_x, car_y, car_z)
end
local dist_mall = math.sqrt((car_x - mx) * (car_x - mx) + (car_z - mz) * (car_z - mz))
assert(dist_mall >= 7.0, "Car must collide solidly with shopping mall (dist=" .. dist_mall .. ")")
assert(crash_count == 1, "Crashing into shopping mall above 45 mph must trigger crash sound (got " .. crash_count .. ")")
print("house_dist=" .. dist_fast .. " mall_dist=" .. dist_mall .. " last_crash_mph=" .. last_crash_mph)
end
function test_front_steering_and_wheel_geometry()
start()
place_car_on_road(0)
car_x = 0
car_z = 0
car_yaw = 0
car_yaw_rate = 0
car_vx = 0
car_vy = 0
car_vz = 12.0
last_px = car_x
last_pz = car_z
entity.place(0, car_x, car_y, car_z)
for i = 1, 20 do
step_car(1 / 60, 0, 0, 1, 0, 0)
entity.place(0, car_x, car_y, car_z)
end
local rear_lat = car_lat_speed - car_yaw_rate * WHEEL_OZ
local front_lat = car_lat_speed + car_yaw_rate * WHEEL_OZ
assert(car_yaw > 5.0, "Front-steered turn should turn car left (yaw=" .. car_yaw .. ")")
assert(front_lat > 0.5, "Front axle should swing into the turn (front_lat=" .. front_lat .. ")")
assert(math.abs(rear_lat) < math.abs(front_lat) * 0.45, "Rear axle should track cleanly without swinging out like a center pivot (rear_lat=" .. rear_lat .. " front_lat=" .. front_lat .. ")")
place_car_on_road(0)
car_yaw = 0
car_yaw_rate = 0
car_vx = 0
car_vz = -6.0
entity.place(0, car_x, car_y, car_z)
for i = 1, 20 do
step_car(1 / 60, 0, 0, 1, 0, 0)
entity.place(0, car_x, car_y, car_z)
end
assert(car_yaw < -2.0, "Steering left while reversing should swing front right and decrease yaw (yaw=" .. car_yaw .. ")")
print("front_steer ok front_lat=" .. front_lat .. " rear_lat=" .. rear_lat .. " rev_yaw=" .. car_yaw)
end
function test_rigid_body_collisions()
start()
local total_bodies = physics3d.stats(0)
local expected_bodies = 1 + ROAD_SLOTS + ACTIVE_NEIGHS * NEIGH_ROAD_SEGS
assert(total_bodies == expected_bodies, "Expected " .. expected_bodies .. " rigid bodies (car + highway + neighborhood roads), got " .. total_bodies)
assert(car_body >= 0, "Car rigid body should be created")
assert(body3d.get(car_body, 15) == 1, "Car rigid body should be dynamic (mode 1)")
assert(body3d.get(road_bodies[1], 15) == 0, "Highway road rigid body should be static (mode 0)")
assert(body3d.get(neigh_road_bodies[1][1], 15) == 0, "Neighborhood road rigid body should be static (mode 0)")
local hw_z = 20.0
local hw_x = road_center_x(hw_z)
local hw_y = road_height_at_z(hw_z)
local hit_hw, dist_hw = body3d.raycast(hw_x, hw_y + 5.0, hw_z, 0, -1, 0, 12.0)
assert(hit_hw >= 0 and hit_hw ~= car_body, "Raycast should hit highway static rigid body at z=20")
assert(math.abs((hw_y + 5.0 - dist_hw) - hw_y) < 0.25, "Highway rigid body top surface should match road_height_at_z")
local sx = neigh_vseg_cx[1][1]
local sz = neigh_vseg_cz[1][1]
local sy = neigh_vseg_top_y[1][1]
local hit_sr, dist_sr = body3d.raycast(sx, sy + 5.0, sz, 0, -1, 0, 12.0)
assert(hit_sr >= 0 and hit_sr ~= car_body, "Raycast should hit neighborhood side road rigid body")
assert(math.abs((sy + 5.0 - dist_sr) - sy) < 0.25, "Neighborhood road rigid body top surface should match side road top_y")
car_x = 12.0
car_z = 12.0
reset_car()
assert(math.abs(body3d.get(car_body, 0) - car_x) < 0.05, "reset_car should place car_body at car_x")
assert(math.abs(body3d.get(car_body, 1) - (car_y + CAR_BODY_HALF_H)) < 0.05, "reset_car should place car_body at car_y + half height")
print("rigid_bodies=" .. total_bodies .. " hw_hit_y=" .. (hw_y + 5.0 - dist_hw) .. " sr_hit_y=" .. (sy + 5.0 - dist_sr))
end
function test_high_speed_slalom_stability()
start()
place_car_on_road(0)
car_yaw = 0
car_yaw_rate = 0
car_vx = 0
car_vy = 0
car_vz = 42.0
car_fwd_speed = 42.0
car_gear = 6
prev_fwd_vel = 42.0
local max_lat = 0
local max_yr = 0
local max_yaw_dev = 0
for cycle = 1, 6 do
local steer_dir = 1
if (cycle - math.floor(cycle / 2) * 2) == 0 then
steer_dir = -1
end
for f = 1, 12 do
step_car(1 / 48, 1, 0, steer_dir, 0, 0)
entity.place(0, car_x, car_y, car_z)
if math.abs(car_lat_speed) > max_lat then max_lat = math.abs(car_lat_speed) end
if math.abs(car_yaw_rate) > max_yr then max_yr = math.abs(car_yaw_rate) end
if math.abs(wrap_deg(car_yaw)) > max_yaw_dev then max_yaw_dev = math.abs(wrap_deg(car_yaw)) end
end
end
assert(max_yr < 1.2, "High-speed slalom should not spin out (max_yaw_rate=" .. max_yr .. ")")
assert(max_lat < 5.0, "High-speed slalom should keep lateral slip controlled (max_lat=" .. max_lat .. ")")
assert(max_yaw_dev < 45.0, "High-speed slalom should stay controllable without spinning around (max_yaw_dev=" .. max_yaw_dev .. ")")
assert(car_fwd_speed > 25.0, "Car should maintain forward speed during slalom (fwd=" .. car_fwd_speed .. ")")
print("slalom ok max_yr=" .. max_yr .. " max_lat=" .. max_lat .. " max_yaw_dev=" .. max_yaw_dev .. " fwd=" .. car_fwd_speed)
end
function test_road_surface_flush_on_hills_and_curves()
start()
local max_err = 0.0
local max_roll = 0.0
for z = 0, 76, 4 do
update_road_around(z, false)
local cx = road_center_x(z)
local yaw = road_yaw_at(z)
local fx = math.sin(yaw)
local fz = math.cos(yaw)
local rx = fz
local rz = -fx
for lat = -5.5, 5.5, 5.5 do
local px = cx + rx * lat
local pz = z + rz * lat
eval_surface_at(px, pz, fx, fz, rx, rz)
if math.abs(surf_roll_out) > max_roll then
max_roll = math.abs(surf_roll_out)
end
local hit, dist = body3d.raycast(px, 40.0, pz, 0, -1, 0, 60.0)
assert(hit >= 0, "Highway body3d raycast should hit at z=" .. z .. " lat=" .. lat)
if hit ~= car_body then
local ray_y = 40.0 - dist
local err = math.abs((surf_y_out - CAR_RIDE_CLEARANCE) - ray_y)
if err > max_err then
max_err = err
end
end
end
end
assert(max_roll < 2.0, "Flat cross-section curved road should not produce bogus sideways roll (got " .. max_roll .. ")")
assert(max_err < 0.08, "Road surface evaluation should stay flush with body3d road hitbox (max_err=" .. max_err .. ")")
print("flush_road ok max_err=" .. max_err .. " max_roll=" .. max_roll)
end
function test_highway_gas_stations()
start()
update_gas_stations_around(GAS_FIRST_Z, false)
local gx = gas_x[1]
local gy = gas_y[1]
local gz = gas_z[1]
local gfx = gas_fx[1]
local gfz = gas_fz[1]
local grx = gas_rx[1]
local grz = gas_rz[1]
assert(math.abs(gx) < 500 and gy > -20, "Gas station 0 should spawn near highway")
local bay_x = gx + gfx * (-2.5)
local bay_z = gz + gfz * (-2.5)
eval_surface_at(bay_x, bay_z, gfx, gfz, grx, grz)
assert(surf_on_road_out == 1, "Gas station forecourt should count as paved road surface")
assert(math.abs((surf_y_out - CAR_RIDE_CLEARANCE) - gy) < 0.15, "Forecourt surface should match gas station deck height")
car_x = bay_x
car_y = gy + CAR_RIDE_CLEARANCE
car_z = bay_z
car_vx = 0
car_vz = 0
car_speed = 0
car_fuel = 50.0
for i = 1, 30 do
step_car(1.0 / 60.0, 0, 0, 0, 0, 0)
end
assert(car_refueling == 1, "Car stopped under gas station canopy should be refueling")
assert(car_fuel > 60.0, "Fuel should increase while refueling at gas station (got " .. car_fuel .. ")")
local store_x = gx + gfx * 5.0
local store_z = gz + gfz * 5.0
resolve_world_collisions(store_x, gy + 0.1, store_z, gfx * 10.0, gfz * 10.0, gfx, gfz)
assert(col_hit == 1, "Gas station convenience store should have solid OBB collision")
print("gas_stations ok gx=" .. gx .. " gz=" .. gz .. " fuel=" .. car_fuel)
end
function test_far_lod_visibility()
start()
update_road_around(0, true)
update_neighborhoods_around(0, true)
update_gas_stations_around(0, true)
local far_l2_idx = ROAD_LOD2_START_OFF + ROAD_LOD2_AHEAD - 1
local far_l2_slot = ROAD_LOD2_BASE + ROAD_LOD2_BEHIND + (far_l2_idx - math.floor(far_l2_idx / ROAD_LOD2_AHEAD) * ROAD_LOD2_AHEAD)
local far_l2_z = entity.get(far_l2_slot, 2)
assert(far_l2_z > 300.0, "LOD2 highway should extend >300m ahead (got " .. far_l2_z .. ")")
local far_l3_idx = ROAD_LOD3_START_OFF + ROAD_LOD3_AHEAD - 1
local far_l3_slot = ROAD_LOD3_BASE + ROAD_LOD3_BEHIND + (far_l3_idx - math.floor(far_l3_idx / ROAD_LOD3_AHEAD) * ROAD_LOD3_AHEAD)
local far_l3_z = entity.get(far_l3_slot, 2)
assert(far_l3_z > 800.0, "LOD3 highway should extend >800m ahead (got " .. far_l3_z .. ")")
local back_l3_idx = -ROAD_LOD3_BEHIND_OFF - ROAD_LOD3_BEHIND + 1
local back_l3_slot = ROAD_LOD3_BASE + (back_l3_idx - math.floor(back_l3_idx / ROAD_LOD3_BEHIND) * ROAD_LOD3_BEHIND)
local back_l3_z = entity.get(back_l3_slot, 2)
assert(back_l3_z < -550.0, "LOD3 highway should also extend <-550m behind (got " .. back_l3_z .. ")")
local far_n_z = entity.get(FAR_NEIGH_SLOT_BASE + FAR_NEIGHS - 1, 2)
assert(far_n_z > 650.0, "Far LOD neighborhoods should extend >650m ahead (got " .. far_n_z .. ")")
local far_g_z = gas_z[2]
assert(far_g_z > 350.0, "Active gas stations should extend >350m ahead (got " .. far_g_z .. ")")
print("far_lod ok lod2_z=" .. far_l2_z .. " lod3_z=" .. far_l3_z .. " back_l3_z=" .. back_l3_z .. " far_neigh_z=" .. far_n_z)
end
