# HANDOFF
Updated: 2026-11-30 14:48

## Game summary
Mesh driving game on a procedural highway with neighborhoods, highway gas stations, custom car physics, engine/wind audio, crash/skid FX, and separate wheel entities that spin and steer. Scripts are split: entry is scripts/main.lua; modules live under scripts/base/ and scripts/story/.

## Current task
Done: fixed a Play compile failure. pinecone-project.json had last_game pointing at scripts/base/world.lua (a module). Play then treated cleanup_physics3d as an illegal top-level callback (line 12: supported callbacks start/update/draw). Restored last_game to scripts/main.lua, started preview on that path, and saved the project.

## Recent changes
- pinecone-project.json: last_game scripts/base/world.lua -> scripts/main.lua
- No game-logic edits; modules are fine when imported from main.lua

## Verification
- pinecone_check scripts/main.lua: OK, mode=mesh, 14536 instructions
- pinecone_preview start path=scripts/main.lua: ok, running, over_budget null
- pinecone_save_project: saved

## Next steps
1. Keep Play / last_game on scripts/main.lua only; never set last_game to a base/ or story/ module
2. Optional playtest items from INDEX remain open

## Known problems
- Compiling any scripts/base/*.lua or scripts/story/*.lua alone fails (no api_version/set_mode); that is expected for import modules
- pinecone_screenshot target=preview can return a stale pane image while the game runs
