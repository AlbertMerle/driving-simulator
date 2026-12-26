-- ===========================================================================
-- main.lua - entry point for the driving game.
-- Everything worth reading lives in scripts/base/*.lua; this file only
-- declares the mode, imports the assets, imports the modules in dependency
-- order and forwards start() / update(dt) / draw() to them.
--
-- Module map (dependency order, each file may use the ones above it):
--   base/config.lua       constants only
--   base/road.lua         highway centreline, deck heights, surface queries
--   base/road_gen.lua     places highway segments and far LOD rings
--   base/neighborhood.lua side streets, houses, mall, their collision data
--   base/gas_station.lua  station placement, forecourt, solid buildings
--   base/physics.lua      sphere-vs-oriented-box and world collision
--   base/shaders.lua      camera post-processing presets
--   base/car.lua          car state, wheels, fuel, spawn
--   base/car_physics.lua  step_car: the driving simulation
--   base/audio.lua        engine, wind and gearbox audio
--   base/camera.lua       chase camera lag
--   base/hud.lua          gauges and draw()
--   base/world.lua        build_world(), reset_car(), drive_tick()
--   story/tests.lua       the 14 regression tests
-- ===========================================================================
api_version(2)
set_mode("mesh")
import_model(0, "models/car.glb")
import_model(1, "models/road_seg.glb")
import_model(2, "models/side_road_seg.glb")
import_model(3, "models/house_cottage.glb")
import_model(4, "models/house_suburban.glb")
import_model(5, "models/house_modern.glb")
import_model(6, "models/shopping_mall.glb")
import_model(7, "models/wheel.glb")
import_model(8, "models/gas_station.glb")
import_model(9, "models/road_seg_lod1.glb")
import_model(10, "models/road_seg_lod2.glb")
import_model(11, "models/neigh_lod.glb")
import_model(12, "models/road_seg_lod3.glb")
import_audio(0, "sounds/engine_1000.wav", "effect")
import_audio(1, "sounds/engine_2000.wav", "effect")
import_audio(2, "sounds/engine_3000.wav", "effect")
import_audio(3, "sounds/engine_4000.wav", "effect")
import_audio(4, "sounds/engine_5000.wav", "effect")
import_audio(5, "sounds/engine_6000.wav", "effect")
import_audio(6, "sounds/shift.wav", "effect")
import_audio(7, "sounds/wind_low.wav", "ambience")
import_audio(8, "sounds/wind_high.wav", "ambience")
import_audio(9, "sounds/car_crash.wav", "effect")
import_audio(10, "sounds/tire_screech.wav", "effect")
import_shader(0, "shaders/sunny_bloom.glsl")
import_shader(1, "shaders/golden_hour.glsl")
import_shader(2, "shaders/cool_cinema.glsl")
import_script("base/config.lua")
import_script("base/road.lua")
import_script("base/road_gen.lua")
import_script("base/neighborhood.lua")
import_script("base/gas_station.lua")
import_script("base/physics.lua")
import_script("base/shaders.lua")
import_script("base/car.lua")
import_script("base/car_physics.lua")
import_script("base/audio.lua")
import_script("base/camera.lua")
import_script("base/hud.lua")
import_script("base/world.lua")
import_script("story/tests.lua")

function start()
build_world()
end

function update(dt)
drive_tick(dt)
end
