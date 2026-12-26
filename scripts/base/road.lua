-- ===========================================================================
-- road.lua - the highway itself: centerline, deck heights, surface queries.
-- This file answers "where is the road and how high is it?" for the car,
-- the camera and the tests. Placement of segments lives in road_gen.lua.
-- ===========================================================================

-- Highway centerline -------------------------------------------------------
function road_center_x(z)
return 24.0 * math.sin(z * 1.4) + 10.0 * (1.0 - math.cos(z * 2.6))
end

function road_yaw_at(z)
local x0 = road_center_x(z - 2.0)
local x1 = road_center_x(z + 2.0)
return math.atan2(x1 - x0, 4.0)
end

-- Distance from a point to a segment, used to find the nearest side road ---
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

-- Side road (neighborhood street) distance and deck -----------------------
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

-- How far above the terrain the paved surface sits at this point -----------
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

-- Road deck height along Z ------------------------------------------------
cached_node_h = {}
cached_road_idx = -999999
cached_road_y_prev = 4
cached_road_y_next = 4
cached_road_seg_len = 4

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

-- How much of this point is paved (1 = fully on the deck) ------------------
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

-- Highway deck query (written by road_gen.place_road_segment) --------------
query_highway_deck_state_reset = 0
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

-- Surface sampling: the single entry point for "what is under this point?" -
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

-- Evaluate the ground under all four wheels: y, pitch, roll, on-road state -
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
