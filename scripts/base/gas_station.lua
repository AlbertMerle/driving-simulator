-- ===========================================================================
-- gas_station.lua - highway gas stations: placement along the road, the
-- drivable forecourt deck, the solid building boxes and the "near a station"
-- test used by surface sampling.
-- ===========================================================================

-- One pool of stations ----------------------------------------------------
gas_pool_gidx = { -999999, -999999, -999999, -999999 }
gas_base_idx = -999999
gas_x = { 0, 0, 0, 0 }
gas_y = { -100, -100, -100, -100 }
gas_z = { -999999, -999999, -999999, -999999 }
gas_fx = { 0, 0, 0, 0 }
gas_fz = { 1, 1, 1, 1 }
gas_rx = { 1, 1, 1, 1 }
gas_rz = { 0, 0, 0, 0 }
gas_deck_y = 0

-- Solid collision boxes in station-local space:
-- { along, across, half_along, half_across, height }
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

-- Place one station beside the highway -----------------------------------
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

-- Keep the active stations around the car ---------------------------------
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

-- How much of this point is on a forecourt (1 = fully paved) --------------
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

-- Is this point within a station's courtyard (plus padding)? --------------
function near_any_gas_station(x, z, pad)
for k = 1, ACTIVE_GAS do
if math.abs(x - gas_x[k]) < 20.0 + pad and math.abs(z - gas_z[k]) < 20.0 + pad then
return true
end
end
return false
end
