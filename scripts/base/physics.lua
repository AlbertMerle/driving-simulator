-- ===========================================================================
-- physics.lua - the car's collision against the world: highway embankment,
-- house and mall boxes, side-road embankments and gas station buildings.
-- Pure geometry: sphere-vs-oriented-box, no entities or bodies.
-- ===========================================================================

-- Written by test_sphere_obb / resolve_world_collisions, read by the caller -
col_out_x = 0
col_out_z = 0
col_hit = 0
col_nx = 0
col_nz = 0
col_max_vn = 0
obb_pen_out = 0
obb_nx_out = 0
obb_nz_out = 0

-- Does a circle at (sx, sz) overlap the oriented box at (bx, bz)?
-- Returns the penetration depth; the normal comes back in obb_nx/nz_out.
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

-- Push a moving car out of every solid thing it overlaps ---------------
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
-- Neighborhood buildings (houses and the mall) ---------------------------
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
-- Side-road embankments: a raised street is a wall from below ------------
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
-- Gas station buildings and pumps ---------------------------------------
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
