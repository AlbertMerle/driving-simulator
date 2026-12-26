-- ===========================================================================
-- neighborhood.lua - procedurally generated neighborhoods beside the highway:
-- the curved side streets, their lots, houses and the shopping mall, plus the
-- collision data the car tests against.
-- ===========================================================================

-- One pool of entities per active neighborhood ----------------------------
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

-- Which neighborhood index the pools are currently holding ----------------
neigh_base_idx = 999999

neigh_road_bodies = {}

-- Deterministic pseudo-random value for a neighborhood --------------------
function neigh_hash(n_idx, k)
local v = math.sin(n_idx * 127.1 + k * 311.7) * 43758.5453
return v - math.floor(v)
end

-- Ground height across a side road, taken from the highest of three samples
function side_road_cross_h(px, pz, dir_x, dir_z)
local rx = -dir_z
local rz = dir_x
local hc = terrain.height(px, pz)
local hp = terrain.height(px + rx * 3.8, pz + rz * 3.8)
local hn = terrain.height(px - rx * 3.8, pz - rz * 3.8)
return math.max(hc, math.max(hp, hn))
end

-- Building footing: the lowest ground under its footprint, slightly sunk ---
function ground_building_y(bx, bz, fx, fz, hx, hz)
local h0 = terrain.height(bx, bz)
local h1 = terrain.height(bx + fx * hz, bz + fz * hz)
return math.min(h0, h1) - 0.42
end

-- Lay a street along a polyline, smoothing its height along the way -------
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

-- Turn street nodes into building plots (position + facing) --------------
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

-- Build one neighborhood into its entity pool -----------------------------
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

-- Keep the two nearby neighborhoods and the far proxies around the car ----
function update_neighborhoods_around(z_pos, force_all)
local cur
if z_pos >= 0 then
cur = math.max(0, math.floor((z_pos - NEIGH_FIRST_Z - 25.0) / NEIGH_SPACING + 0.5))
else
cur = math.floor((z_pos - NEIGH_FIRST_Z) / NEIGH_SPACING + 0.5)
end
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
-- Far proxy sits on the TERRAIN under its own footprint (lowest point, so it never floats), not on the road height.
local pfx = math.sin(fyaw)
local pfz = math.cos(fyaw)
local prx = pfz
local prz = -pfx
local ground_min = terrain.height(fx, fz)
for sl = -1, 1 do
for sw = -1, 1 do
local gh = terrain.height(fx + pfx * sl * 52.0 + prx * sw * 34.0, fz + pfz * sl * 52.0 + prz * sw * 34.0)
if gh < ground_min then ground_min = gh end
end
end
local fslot = FAR_NEIGH_SLOT_BASE + (f - 1)
entity.place(fslot, fx, ground_min - 0.6, fz)
entity.yaw(fslot, fyaw)
entity.pitch(fslot, 0)
entity.roll(fslot, 0)
end
end
end

-- Is this point inside (or near) a generated neighborhood? ----------------
function near_any_neighborhood(x, z, pad)
for k = 1, ACTIVE_NEIGHS do
if x >= neigh_min_x[k] - pad and x <= neigh_max_x[k] + pad and z >= neigh_min_z[k] - pad and z <= neigh_max_z[k] + pad then
return true
end
end
return false
end
