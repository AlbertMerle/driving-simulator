-- ===========================================================================
-- tests.lua - the game's regression tests.
-- Run headless with pinecone_run_tests; every test_* function is called once
-- after start(). They assert on the real physics and world state, so they are
-- the proof that splitting the game into files changed no behaviour.
-- ===========================================================================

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
local seg0_x = entity.get(ROAD_BASE, 0)
local seg0_y = entity.get(ROAD_BASE, 1)
local seg0_z = entity.get(ROAD_BASE, 2)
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
assert(neigh_col_count[1] >= NEIGH_HOUSES, "Neighborhood should have more houses (got " .. neigh_col_count[1] .. ")")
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
for i = 1, 8 do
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
assert(far_l2_z > 250.0, "LOD2 highway should extend >250m ahead (got " .. far_l2_z .. ")")
local far_l3_idx = ROAD_LOD3_START_OFF + ROAD_LOD3_AHEAD - 1
local far_l3_slot = ROAD_LOD3_BASE + ROAD_LOD3_BEHIND + (far_l3_idx - math.floor(far_l3_idx / ROAD_LOD3_AHEAD) * ROAD_LOD3_AHEAD)
local far_l3_z = entity.get(far_l3_slot, 2)
assert(far_l3_z > 700.0, "LOD3 highway should extend >700m ahead (got " .. far_l3_z .. ")")
local back_l3_idx = -ROAD_LOD3_BEHIND_OFF - ROAD_LOD3_BEHIND + 1
local back_l3_slot = ROAD_LOD3_BASE + (back_l3_idx - math.floor(back_l3_idx / ROAD_LOD3_BEHIND) * ROAD_LOD3_BEHIND)
local back_l3_z = entity.get(back_l3_slot, 2)
assert(back_l3_z < -550.0, "LOD3 highway should also extend <-550m behind (got " .. back_l3_z .. ")")
local far_n_z = entity.get(FAR_NEIGH_SLOT_BASE + FAR_NEIGHS - 1, 2)
assert(far_n_z > 500.0, "Far LOD neighborhoods should extend >500m ahead (got " .. far_n_z .. ")")
local far_g_z = gas_z[2]
assert(far_g_z > 350.0, "Active gas stations should extend >350m ahead (got " .. far_g_z .. ")")
print("far_lod ok lod2_z=" .. far_l2_z .. " lod3_z=" .. far_l3_z .. " back_l3_z=" .. back_l3_z .. " far_neigh_z=" .. far_n_z)
end

function test_reverse_direction_road_and_lod_symmetry()
start()
local test_zs = { 0.0, -7.8, -27.9, -73.9, -150.0, -300.0 }
for i = 1, #test_zs do
local z_pos = test_zs[i]
update_road_around(z_pos, false)
local cur_idx = math.floor(z_pos / ROAD_Z_STEP + 0.5)
local min_z = 999999.0
local max_z = -999999.0
for s = 0, ROAD_SLOTS - 1 do
local ez = entity.get(ROAD_BASE + s, 2)
if ez < min_z then min_z = ez end
if ez > max_z then max_z = ez end
end
assert(z_pos - min_z >= 44.0, "LOD0 should extend >=44m in -Z at z=" .. z_pos .. " (got " .. (z_pos - min_z) .. ")")
assert(max_z - z_pos >= 44.0, "LOD0 should extend >=44m in +Z at z=" .. z_pos .. " (got " .. (max_z - z_pos) .. ")")
for s = 0, ROAD_LOD2_SLOTS - 1 do
local l2_z = entity.get(ROAD_LOD2_BASE + s, 2)
local l2_near = math.abs(l2_z - z_pos) - ROAD_LOD2_LEN * 0.5
assert(l2_near >= 50.0, "LOD2 should never enter foreground <50m at z=" .. z_pos .. " (got " .. l2_near .. ")")
end
for s = 0, ROAD_LOD3_SLOTS - 1 do
local l3_z = entity.get(ROAD_LOD3_BASE + s, 2)
local l3_near = math.abs(l3_z - z_pos) - ROAD_LOD3_LEN * 0.5
assert(l3_near >= 140.0, "LOD3 should never enter foreground <140m at z=" .. z_pos .. " (got " .. l3_near .. ")")
end
local check_idx = cur_idx - 2
local check_slot = 1 + (check_idx - math.floor(check_idx / ROAD_SLOTS) * ROAD_SLOTS)
local check_eslot = ROAD_BASE + check_slot - 1
assert(math.abs(entity.get(check_eslot, 2) - check_idx * ROAD_Z_STEP) < 0.01, "Road segment Z must be fixed at idx * ROAD_Z_STEP")
end
print("reverse_lod_symmetry ok")
end
