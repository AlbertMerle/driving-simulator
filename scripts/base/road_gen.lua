-- ===========================================================================
-- road_gen.lua - procedural highway generation: places the LOD0 road segments
-- and the three far LOD rings around the car as it drives.
-- Deck queries themselves are in road.lua; this file only moves the models.
-- ===========================================================================

-- Highway segment state (written by place_road_segment, read by road.lua) --
hw_seg_cx = {}
hw_seg_cz = {}
hw_seg_ux = {}
hw_seg_uz = {}
hw_seg_top_y = {}
hw_seg_slope = {}

-- Which road index each LOD ring is currently centered on ------------------
road_base_idx = 999999
road_lod1_base_idx = -999999
road_lod2_base_idx = -999999
road_lod3_base_idx = -999999
far_neigh_base_idx = -999999

road_bodies = {}

function place_road_segment(idx)
local slot = 1 + (idx - math.floor(idx / ROAD_SLOTS) * ROAD_SLOTS)
local entity_slot = ROAD_BASE + slot - 1
local cz = idx * ROAD_Z_STEP
local cx = road_center_x(cz)
local yaw = road_yaw_at(cz)
compute_road_y_bounds(idx)
local parity = idx - math.floor(idx / 2) * 2
local top_y = (cached_road_y_prev + cached_road_y_next) * 0.5 + parity * 0.002
local pitch = math.atan2(cached_road_y_next - cached_road_y_prev, cached_road_seg_len)
entity.place(entity_slot, cx, top_y - 1.15, cz)
entity.yaw(entity_slot, yaw)
entity.pitch(entity_slot, pitch)
entity.roll(entity_slot, 0)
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
place_lod1_behind_seg(l1_cur - ROAD_LOD1_BEHIND_OFF - b)
end
for a = 0, ROAD_LOD1_AHEAD - 1 do
place_lod1_ahead_seg(l1_cur + ROAD_LOD1_START_OFF + a)
end
road_lod1_base_idx = l1_cur
elseif l1_cur == road_lod1_base_idx + 1 then
place_lod1_behind_seg(l1_cur - ROAD_LOD1_BEHIND_OFF)
place_lod1_ahead_seg(l1_cur + ROAD_LOD1_START_OFF + ROAD_LOD1_AHEAD - 1)
road_lod1_base_idx = l1_cur
elseif l1_cur == road_lod1_base_idx - 1 then
place_lod1_behind_seg(l1_cur - ROAD_LOD1_BEHIND_OFF - ROAD_LOD1_BEHIND + 1)
place_lod1_ahead_seg(l1_cur + ROAD_LOD1_START_OFF)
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
