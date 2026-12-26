-- ===========================================================================
-- shaders.lua - the camera post-processing presets (bloom / golden hour /
-- cool cinema) and the parameters they are fed each tick.
-- Press F in game to cycle through them, including "off".
-- ===========================================================================

shader_mode = -1
shader_boost_amt = 0
shader_crash_flash = 0

function update_shader_params()
if shader_mode < 0 then
return
end
local speed_n = math.clamp(car_speed / MAX_SPEED_MPS, 0.0, 1.0)
camera.shader_param(0, speed_n)
camera.shader_param(1, shader_boost_amt)
camera.shader_param(2, shader_crash_flash)
camera.shader_param(3, SHADER_BLOOM)
end

function apply_shader_mode()
camera.shader(shader_mode)
update_shader_params()
end
