# Naruto RPG — DEV

One playable Godot RPG project, maintained on `product/total-game-completion`. This is a development build, not a public release. Existing source holds and the art-approval backlog remain in effect.

## Play the Web DEV build

Download and extract the `NARU-One-Game-V2-P7-Web-DEV` artifact from the latest successful [Godot DEV workflow](https://github.com/vuanhtuan161094-byte/Naru/actions/workflows/godot-smoke.yml) run for this branch. Keep the extracted files together.

- Windows: run `START_WEB.bat`.
- macOS/Linux: run `python3 START_WEB.py`.

The launcher opens the game from localhost. Keep its terminal window open while playing, and press Ctrl+C there to stop the server. The Godot Web export is a self-contained multi-file package; opening `index.html` with `file://` will not work. Save data stays in the browser, so use the in-game JSON export to back it up.

## Run from Godot

Open `project.godot` in Godot 4.4.1 and run the project. The project and Web artifact use the same game code and save model.

## Project status

- [Gameplay status](GAMEPLAY_STATUS.md) and [production backlog](TOTAL_PRODUCTION_BACKLOG.md) track implemented scope, exact-SHA evidence and open work.
- [Art asset backlog](ART_ASSET_BACKLOG.csv) tracks roster identities that still need approved production art. Missing art uses the existing runtime fallback; the backlog does not block gameplay.
- The registry includes 144 ninja, 1,152 skill records, 864 passives, 54 forms, 12 combos, 150 resources, 30 buildings, 63 recipes and 120 campaign stages. Catalog counts do not certify every authored effect or balance value.

The Web build, screenshots, Godot combat video and QA logs are attached to workflow runs. No merge to `main`, force-push, public deployment or art promotion is authorized by this README.
