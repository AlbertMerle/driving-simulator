-- ===========================================================================
-- car.lua - the car as an object: its state, its four wheel entities, its
-- fuel tank, spawning it on the road and resetting it.
-- The driving simulation itself is in car_physics.lua.
-- ===========================================================================

-- Tank -------------------------------------------------------------------
car_fuel = 100.0
car_refueling = 0

-- Rigid body handle and the last physics step we synced with ---------------
car_body = -1
last_phys_step = 0

-- Pose and motion --------------------------------------------------------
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

-- Wheel visuals ----------------------------------------------------------
wheel_spin = 0

-- Crashes ----------------------------------------------------------------
crash_cooldown = 0
crash_count = 0
last_crash_mph = 0

-- Skid marks left on the road --------------------------------------------
skid_idx = 0
skid_dist = 0

-- Throttle caches so world updates only run when the car has moved enough -
neigh_last_check_z = 0
gas_last_check_z = 0

-- Four wheel entities are parented to the car body ------------------------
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

-- Spin the wheels with road speed and aim the fronts with the steering ----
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

-- Burn fuel while driving, refill while parked under a station canopy ----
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

-- Put the car in the right-hand lane of the highway at this Z ------------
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
