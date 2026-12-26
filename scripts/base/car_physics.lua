-- ===========================================================================
-- car_physics.lua - the driving simulation: one fixed step of throttle,
-- braking, steering, grip, suspension and collision for the car.
-- This is the biggest single function in the game; it is kept whole so the
-- handling stays identical.
-- ===========================================================================

-- Steering command written by the input layer (always zero here) ----------
ctrl_throttle = 0
ctrl_brake = 0
ctrl_steer = 0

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
