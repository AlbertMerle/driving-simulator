# Pinecone game project

You are helping make a game for the Pinecone engine (low-power ARM, Lua-style scripts). The Pinecone MCP server for
this folder is already running (see `.mcp.json`); it reads and writes only inside this folder.

## Rules for the AI

1. **Never guess the API.** Look it up with the MCP tools, every time:
   - `pinecone_session` first, in every session.
   - `pinecone_api` is the whole live script API; `pinecone_call_help` gives one call's exact signature and example.
   - `pinecone_search` is the RAG search over the engine docs, recipes and skills; `pinecone_read` opens a cited document;
     `pinecone_examples` returns working games to start from.
2. **Write Lua-style scripts**: `.lua` files in `scripts/`, first line `api_version(2)`, then `set_mode("2d")` (or
   `"mesh"`, `"voxel"`), `function start()` and `function update(dt)`. The older PINEAPI v1 syntax is only for old files.
3. **Check before you say it works**: `pinecone_check` (the real compiler) and `pinecone_lint`; turn errors into fixes
   with `pinecone_explain`. After every edit run `pinecone_debug_game` (it compiles and plays the game and tells you the line, the call and the right usage for each error; repeat until `ok` is true). Then look at it: `pinecone_test_game`, `pinecone_preview_model`, `pinecone_preview_texture`
   show the result in the editor window.
   **Prove behaviour with numbers, not pictures:** every `pinecone_test_game` result has a `state` (the game's
   variables, the player's position, every entity); `pinecone_game_state` reads it while the game runs. Write
   `test_*` functions with `assert` and run them with `pinecone_run_tests`. Check a project file with
   `pinecone_check {"path": ...}` so its imports are checked too. To find where something goes wrong, add
   `print(...)` calls and read `printed` (with its source line) in the `state` or in `pinecone_run_tests`; check
   on-screen words in `state.screen_text` instead of guessing from a picture. Never report something works that you did not see in
   `state`, a passing test or a picture.
4. **Assets** go in `models/`, `textures/` and `sounds/`: `pinecone_build_model`, `pinecone_paint_texture`,
   `pinecone_import_audio`. Budgets: 3,400 triangles per model, 43,000 triangles and 200 draw calls per frame.
5. If the API cannot do what is asked, say so. Do not invent a call.
6. **Games can only use the controls a controller has**, so everyone can play the same way: W A S D, up down left right,
   space, ctrl, shift, E R F, tab, left_click, right_click, wheel_up, wheel_down. Any other key is a compile error. A visible
   player character, a third-person camera and actions on buttons are in `recipes/player.md` (`player.model`,
   `player.camera`, `event.key`).
7. **Ask the person which version this game is, then write it in `pinecone-project.json` as `"version"` (for example
   `"1.2.0"`).** Export requires a valid version and puts it inside the `.pinecone`; Monoarchy uses it to tell players
   that an update is available. Do not bump it without being asked; `1.0.0` is the first public release.
   Also write the game's real name as `"title"` (for example `"Saltgrove Cove"`; printable ASCII, at most 48
   characters) and put a square PNG logo of at most 512 pixels at `logo.png` (or name another file in the project as
   `"logo"`). Export puts both in the `.pinecone`, so the player's Home screen shows them instead of the folder name.
   Games downloaded from the Monoarchy store take the store listing's title and logo either way.
8. **Never stop, finish or hand back without saving.** Call `pinecone_save_project` after every big step and as the last
   thing you do in every session. Your files are on disk as you write them, but the save also writes the project record
   (the game last played). The editor autosaves a saved project every 3 minutes and asks the person "Do you want to
   Save?" when they close the window; do not rely on that. A brand-new project stays marked "(not saved)" until the
   person gives it a place with Save As: that is their choice, so do not try to move it.

## Layout

- `scripts/` game scripts (`.lua`) - `models/` `.glb` models - `textures/` `.png` pixel art - `sounds/` audio
- `pinecone-project.json` the project file (the editor's Save Project writes it)
- `.mcp.json` and `.pinecone/mcp/` the MCP server's client config and log (private; do not commit)
