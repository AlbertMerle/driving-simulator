# aidata index

Status: active
Current goal: Mesh highway driving game with custom car physics and animated wheels
Next steps:
- Optional playtest tuning of wheel inset/size
- Optional differential wheel spin in turns
- Optional opposing traffic on the new 4-lane highway
Blockers: none
Important paths:
- `scripts/main.lua` — entry point only (must stay `last_game`); imports base/ + story/
- `scripts/base/*.lua` — modules (not playable alone)
- `pinecone-project.json` — title Drive, version 0.1.0; `last_game` must be `scripts/main.lua`
- `models/road_seg.glb` / `textures/highway_4lane.png` — 4-lane highway segment
- `models/car.glb` / `scripts/models/car.glb` — body (no wheels)
- `models/wheel.glb` / `scripts/models/wheel.glb` — separate wheel mesh
- `models/car_with_wheels.glb.bak` — original combined car backup
