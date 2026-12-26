# aidata context

What later agents need in order to continue this project.

## Project
- Purpose: Third-person Mesh driving game on a winding procedural highway with side neighborhoods
- Stack: Pinecone Lua api_version(2), mesh mode, custom car physics (not vehicle.* API)
- How to run: Pinecone editor Play / `pinecone_test_game` / `pinecone_debug_game` on `scripts/main.lua`
- How to test: `pinecone_run_tests` on `scripts/main.lua` (includes `test_steer_only_and_wheel_spin`)

## Highway
- 2-way, 2 lanes per way (painted only; no raised median, no AI traffic)
- `HIGHWAY_MODEL_WIDTH=18`, `HIGHWAY_HALF_WIDTH=7.2`, taper/blend `8.4`
- Spawn offset `HIGHWAY_SPAWN_LANE=3.5` (forward right carriageway)
- Texture source: `textures/highway_4lane.png` baked into `models/road_seg.glb` (keep `models/` and `scripts/models/` in sync)
- Road glb native size still ~10.8×1.15×5.8; X is scaled by `HIGHWAY_MODEL_WIDTH`

## Neighborhood highway join
- Spur starts at `NEIGH_JOIN_DIST` so first mesh near-face meets highway edge (accounts for `SIDE_ROAD_SEG_LEN` overhang vs path spacing)
- First two spur points stay radial (no lateral curve) so the stem is square to the highway
- `NEIGH_JOIN_OVERLAP=0.55` buries the straight stem face past the curved highway edge (chord vs arc)

## Conventions
- Models imported by the script resolve under `scripts/models/` (keep `models/` and `scripts/models/` in sync)
- Entity slots: 0 car, 1–23 road, 28–31 wheels, 32–121 neighborhoods, 122–123 gas stations, 140–199 skid marks
- `NEIGH_HOUSES=16` (cut with shorter HUD text to stay ≤200 draw calls/frame)
- Controls (car-relative, not camera-relative): W/Up drive, S/Down brake, A/D/arrows steer only
- Wheels: `entity.attach` to car + `entity.attach_turn(spin, steer, 0)`; front wheels get steer yaw

## Gotchas
- Play uses `pinecone-project.json` `last_game`. It must be `scripts/main.lua`. Pointing it at a `scripts/base/*` module makes Play fail (e.g. world.lua line 12: only start/update/draw allowed as entry callbacks).
- `entity.attach` child slots must be compile-time literals in 0..31
- Draw budget: long `ui.text` lines cost one draw per character; keep HUD short
- `pinecone_build_model` with `textures{}` atlas can overwrite `*-texture.png` — paint lane art to a separate path first
- Car body mesh needs ground-reaching AABB (undertray) so ride height stays correct without baked wheels
- Original combined car kept as `models/car_with_wheels.glb.bak`
- Pinecone MCP is HTTP at `.mcp.json` port; may not appear in Cursor's dynamic tool catalog — call via JSON-RPC
- Antigravity MCP: global `~/.gemini/config/mcp_config.json` has `pinecone` → `http://127.0.0.1:22744/mcp` (`antigravity mcp list`). Port is set by the open editor project (see `.pinecone/mcp/server.json`); if the editor restarts on a new port, re-run `antigravity mcp add --type http pinecone <url from .mcp.json>`

## Secrets
- Record only where secrets live (env files, password managers). Never store secret values.
