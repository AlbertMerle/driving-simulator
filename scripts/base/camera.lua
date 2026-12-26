-- ===========================================================================
-- camera.lua - the chase camera. It follows the car's yaw with a lag and
-- lets the engine's own follow camera do the smoothing.
-- ===========================================================================

cam_follow_yaw = 0
cam_pull_accum_yaw = 0
cam_pull_accum_pitch = 0

-- Wrap an angle into -180..180 -------------------------------------------
function wrap_deg(a)
while a > 180 do a = a - 360 end
while a < -180 do a = a + 360 end
return a
end

-- Let the camera lag behind the car's heading, then return the look yaw --
function update_camera_orbit(dt, driving)
local yaw_diff = wrap_deg(car_yaw - cam_follow_yaw)
cam_follow_yaw = cam_follow_yaw + yaw_diff * math.min(1, 4.2 * dt)
return player.get(9)
end
