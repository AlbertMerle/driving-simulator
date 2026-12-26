-- ===========================================================================
-- hud.lua - the on-screen gauges: a speedometer, a tachometer and the shadow
-- darkness readout. All drawing happens from draw().
-- ===========================================================================

-- Gauge geometry, built once in start() ----------------------------------
GAUGE_R = 46.0
GAUGE_SLICES = 9
GAUGE_SLICE_H = (GAUGE_R * 2.0) / GAUGE_SLICES
GAUGE_SLICE_DY = {}
GAUGE_SLICE_HW = {}
GAUGE_TICKS = 8
GAUGE_TICK_OX = {}
GAUGE_TICK_OY = {}

gauge_mph_cos = -0.866
gauge_mph_sin = -0.5
gauge_rpm_cos = -0.866
gauge_rpm_sin = -0.5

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

-- Aim both needles from the current speed and RPM ------------------------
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

-- Draw one round gauge (background slices, ticks, needle, hub, digits) ---
function draw_gauge(cx, cy, needle_cos, needle_sin, value, label, red_from)
for i = 1, GAUGE_SLICES do
local hw = GAUGE_SLICE_HW[i]
if hw > 1.0 then
ui.rect(cx - hw, cy + GAUGE_SLICE_DY[i], hw * 2.0, GAUGE_SLICE_H + 0.5, 0.05, 0.06, 0.08, 0.78)
end
end
for i = 1, GAUGE_TICKS + 1 do
if red_from > 0 and i >= red_from then
ui.rect(cx + GAUGE_TICK_OX[i] - 1.5, cy + GAUGE_TICK_OY[i] - 1.5, 3.5, 3.5, 0.95, 0.22, 0.20, 1.0)
else
ui.rect(cx + GAUGE_TICK_OX[i] - 1.5, cy + GAUGE_TICK_OY[i] - 1.5, 3.0, 3.0, 0.85, 0.88, 0.92, 0.95)
end
end
for s = 1, 6 do
local dist = (GAUGE_R - 9.0) * (s / 6.0)
ui.rect(cx + needle_cos * dist - 1.5, cy + needle_sin * dist - 1.5, 3.0, 3.0, 1.0, 0.28, 0.18, 1.0)
end
ui.rect(cx - 3.5, cy - 3.5, 7.0, 7.0, 0.82, 0.84, 0.88, 1.0)
ui.number(cx - 14, cy - GAUGE_R + 15, 1.0, 1, 1, 1, 1, value)
ui.text(cx - 10, cy - GAUGE_R + 5, 0.7, 0.72, 0.76, 0.82, 1, label)
end

function draw()
local mph = math.floor(car_speed * MPS_TO_MPH + 0.5)
local rpm_disp = math.floor(car_rpm + 0.5)
-- Left gauge: MPH speedometer (center 60, 58)
draw_gauge(60, 58, gauge_mph_cos, gauge_mph_sin, mph, "MPH", 0)
-- Right gauge: RPM tachometer (center 164, 58), redline from tick 7
draw_gauge(164, 58, gauge_rpm_cos, gauge_rpm_sin, rpm_disp, "RPM", 7)
local sh_pct = math.floor(SHADOW_DARKNESS_LEVELS[shadow_darkness_idx] * 100 + 0.5)
local hx = screen.width() - 160
if hx < 240 then hx = 240 end
ui.rect(hx - 6, 12, 148, 22, 0.05, 0.06, 0.08, 0.72)
ui.text(hx, 18, 0.9, 0.85, 0.88, 0.92, 1, "Shadow: " .. sh_pct .. "% [E]")
end
