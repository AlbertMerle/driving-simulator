-- ===========================================================================
-- world.lua - builds the world once at startup and resets the car.
-- Spawns the highway segment pools, far LOD rings, neighborhoods, gas
-- stations, the car entity, wheels, camera, lights and audio.
-- ===========================================================================

-- Shadow darkness presets, cycled with E in game --------------------------
SHADOW_DARKNESS_LEVELS = {0.30, 0.45, 0.60, 0.75, 0.85}
shadow_darkness_idx = 3

-- Destroy every rigid body so a rebuilt world starts clean ----------------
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

-- Everything that happens once when the game starts ----------------------
function build_world()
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
-- Flat sky-blue skybox: no panorama, just the engine's own day colour.
-- The sun and the normal fog colour are unchanged.
sky.skybox(-2)
-- Cloud layers a little higher than the default Mesh heights (36 and 52).
sky.cloud_layer(0, 60, 160, 0.5, 1)
sky.cloud_layer(1, 75, 260, 0.42, 1)
terrain.seed(1)
terrain.base(4)
terrain.limits(1, 48)
terrain.layer(0, 1, 12, 96)
terrain.layer(1, 1, 4, 42)
for slot = 1, ROAD_SLOTS do
local entity_slot = ROAD_BASE + slot - 1
entity.spawn(entity_slot, 0, 0, 0, HIGHWAY_MODEL_WIDTH, 1.15, 5.8, 1, 1, 1)
entity.model(entity_slot, 1)
entity.solid(entity_slot, 0)
entity.gravity(entity_slot, 0)
entity.shadow(entity_slot, 0)
entity.cast_shadow(entity_slot, 0)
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
-- Pinebook-friendly defaults: 360p 3D (native 2D HUD), governor on, single 256px shadow pass.
config.set("render.height", 360)
world.render_distance(2, 3)
config.set("lod.terrain_detail", 1)
config.set("lod.far_ring", 1)
config.set("lod.governor", 1)
config.set("render.shadows", 0)
shadow.enable(1)
shadow.resolution(256)
shadow.scale(SHADOW_DARKNESS_LEVELS[shadow_darkness_idx])
shadow.light_scale(1.12)
shadow.indirect(0.35)
shadow.unshadowed(1.0)
shadow.distance(36)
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
shader_mode = -1
shader_boost_amt = 0
shader_crash_flash = 0
apply_shader_mode()
end

-- Put the car back on the road where it started -------------------------
function reset_car()
neigh_last_check_z = 0
gas_last_check_z = 0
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

-- One tick of driving: input, camera, physics, gauges -------------------
function drive_tick(dt)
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
if key_pressed("E") then
shadow_darkness_idx = (shadow_darkness_idx % #SHADOW_DARKNESS_LEVELS) + 1
shadow.scale(SHADOW_DARKNESS_LEVELS[shadow_darkness_idx])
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
