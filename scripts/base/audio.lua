-- ===========================================================================
-- audio.lua - engine, wind, gear-shift and tyre audio.
-- The engine is five looping samples cross-faded by RPM; wind is two
-- ambience loops faded by speed.
-- ===========================================================================

ENGINE_SOUND_RANGE = 45.0
audio_lo = 0
audio_hi = 1
wind_low_vol = 0
wind_high_vol = 0

function update_wind_audio(speed_mps)
local mph = math.abs(speed_mps) * MPS_TO_MPH
local low_norm = math.clamp((mph - 10.0) / 70.0, 0.0, 1.0)
local high_norm = math.clamp((mph - 28.0) / (MAX_SPEED_MPH - 28.0), 0.0, 1.0)
wind_low_vol = low_norm * math.sqrt(low_norm) * 0.42
wind_high_vol = (high_norm * high_norm) * 0.48
set_sound_volume(7, wind_low_vol)
set_sound_volume(8, wind_high_vol)
end

function update_engine_audio(throttle)
local band = math.clamp((car_rpm - 1000.0) / 1000.0, 0.0, 5.0)
local load = 0.36 + throttle * 0.28 + (band / 5.0) * 0.26
if shift_timer > 0 then
load = load * 0.55
end
local lo = math.floor(band)
local hi = math.min(5, lo + 1)
if lo ~= audio_lo then
if audio_lo ~= hi then set_sound_volume(audio_lo, 0.0) end
audio_lo = lo
end
if hi ~= audio_hi then
if audio_hi ~= lo then set_sound_volume(audio_hi, 0.0) end
audio_hi = hi
end
local frac = band - lo
sound.at(lo, car_x, car_y, car_z, ENGINE_SOUND_RANGE)
sound.pitch(lo, math.clamp(car_rpm / ((lo + 1) * 1000.0), 0.5, 2.0))
set_sound_volume(lo, (1.0 - frac) * load)
if hi ~= lo then
sound.at(hi, car_x, car_y, car_z, ENGINE_SOUND_RANGE)
sound.pitch(hi, math.clamp(car_rpm / ((hi + 1) * 1000.0), 0.5, 2.0))
set_sound_volume(hi, frac * load)
end
update_wind_audio(car_speed)
end

-- Automatic gearbox: picks the gear, RPM and the shift hiccup -------------
function update_gear_and_revs(dt, fwd_vel, throttle)
if fwd_vel < -0.4 then
car_gear = -1
local rev_mph = math.abs(fwd_vel) * MPS_TO_MPH
local target_rpm = math.clamp(1000.0 + (rev_mph / 25.0) * 5000.0, 1000.0, 6000.0)
car_rpm = car_rpm + (target_rpm - car_rpm) * math.min(1, 10.0 * dt)
car_revs = (car_rpm - 1000.0) / 5000.0
update_engine_audio(throttle)
return
end
local mph = math.max(0.0, fwd_vel * MPS_TO_MPH)
local g = car_gear
if g < 1 then
g = 1
end
if g < 6 and mph >= GEAR_MAX_MPH[g] and shift_timer <= 0 then
g = g + 1
elseif g > 1 and mph < GEAR_DOWN_MPH[g] and shift_timer <= 0 then
g = g - 1
end
if g > car_gear and car_gear >= 1 then
shift_timer = 0.18
susp_pitch = math.clamp(susp_pitch - 1.2, -2.5, 2.5)
sound.at(6, car_x, car_y, car_z, ENGINE_SOUND_RANGE)
play_sound(6, 0.55, 0, false)
end
car_gear = g
local gear_top = GEAR_MAX_MPH[g]
local target_rpm = math.max(1000.0, (mph / gear_top) * 6000.0)
if mph < 1.5 and throttle > 0 then
target_rpm = math.max(target_rpm, 1000.0 + throttle * 900.0)
end
if shift_timer > 0 then
target_rpm = math.max(1000.0, target_rpm - 700.0)
end
target_rpm = math.clamp(target_rpm, 1000.0, 6000.0)
car_rpm = car_rpm + (target_rpm - car_rpm) * math.min(1, 14.0 * dt)
car_revs = math.clamp((car_rpm - 1000.0) / 5000.0, 0.0, 1.0)
update_engine_audio(throttle)
end
