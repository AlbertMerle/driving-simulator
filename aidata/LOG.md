# aidata log

Append-only conversation and update history.

## 2026-11-30 — fix Play last_game (line 12)
- User: game does not compile; line 12 error
- Done: `last_game` was `scripts/base/world.lua`; Play compiled that module alone and failed on `cleanup_physics3d` (line 12). Set `last_game` to `scripts/main.lua`, preview ok, project saved
- Decisions: only `scripts/main.lua` is the playable entry; base/story modules are import-only
- Next: optional playtest items from INDEX

## 2026-11-30 — Antigravity Pinecone MCP
- User: ensure Pinecone editor MCP is configured in Antigravity
- Done: `antigravity mcp add --type http pinecone http://127.0.0.1:22744/mcp`; listed enabled; initialize against live server ok (`pinecone-agent` 1.0.3)
- Decisions: use Antigravity global MCP config (`~/.gemini/config/mcp_config.json`); URL matches Drive `.mcp.json` / `.pinecone/mcp/server.json`
- Next: if editor port changes after restart, update the Antigravity pinecone URL

## 2026-11-26 — smaller wheels, spin/steer, steer-only controls
- User: make wheels a bit smaller (not flush with rims); spin with speed; steer visually when turning; A/D/arrows only steer (no forward drive); only W/Up drives; body turns only while moving
- Done: split `wheel.glb` from car body; attached wheel ents 28–31 with speed spin + front steer; replaced camera-relative WASD with car-relative throttle/steer; ROAD_SLOTS=23 for draw budget; 7/7 tests pass; project saved
- Decisions: keep custom physics (not vehicle.*); wheels via attach/attach_turn rather than bones
- Next: optional further wheel gap tuning from playtest

## 2026-11-27 — widen highway to 2×2 lanes
- User: widen highway to 2-way, 2 lanes per way (painted markings, no AI traffic)
- Done: rebuilt `road_seg` with 4-lane texture (double yellow + white dashes); `HIGHWAY_MODEL_WIDTH=18`, half/taper 7.2/8.4; spawn at `HIGHWAY_SPAWN_LANE=3.5`; shortened HUD + `NEIGH_HOUSES=16` for draw budget; 11/11 tests pass; debug_game ok (158 draws); project saved
- Decisions: painted divider only; no opposing traffic; keep native road mesh size and scale via entity width
- Next: optional opposing traffic; playtest lane feel

## 2026-11-27 — flush neighborhood roads to highway edge
- User: neighborhood roads clipped into highway; make them flush with the edge
- Done: start spur at `NEIGH_JOIN_DIST` (mesh-edge + segment overhang); keep first stem segment square (no early lateral curve); add `NEIGH_JOIN_OVERLAP=0.4` so the straight face covers the curved highway chord gap; assert in `test_highway_and_neighborhoods`; 11/11 tests pass; project saved
- Decisions: join to `HIGHWAY_MODEL_WIDTH/2`, not painted half-width; slight intentional overlap hides curve gap
- Next: optional playtest if overlap looks too deep on some junctions

## 2026-11-27 — neighborhood join approved
- User: confirmed highway/neighborhood road join looks perfect
- Done: no further code changes; join settings kept (`NEIGH_JOIN_OVERLAP=0.55`, square first stem segment)
- Decisions: current join is the accepted look
- Next: optional playtest items from INDEX remain open
