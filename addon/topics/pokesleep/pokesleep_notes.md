---
entity: TOPIC_POKESLEEP
updated_at: 2026-12-10
version: 2.0.0
---
# Pokémon Sleep Add-on (`pokesleep-addon`)

## 1. Storage Isolation
- All Pokémon Sleep data lives in **`G:\マイドライブ\ポケスリ\`** (the installer rewrites this path if Drive mounts elsewhere). Never write box data into `ai_context/`.
- Notes inside `ポケスリ\` are written in **Japanese** (they are for the player to read too).
- Calculator clone: `%USERPROFILE%\pokesleep-tool` (local SSD; never put `node_modules` on Drive).

## 2. Map of `ポケスリ\`
| Need | File |
| :--- | :--- |
| Hub | `docs\INDEX_ポケスリ総合ハブ.md` |
| User's premises (read before every calculation) | `docs\01_手持ち・厳選\評価規定_共通前提.md` |
| Sample premises (distributor's) | `docs\06_リサーチ\30_厳選評価\シミュレーション規定_共通前提.md` |
| Box roster | `docs\01_手持ち・厳選\手持ちポケモン一覧.md` |
| Per-mon sheets | `手持ちポケモン\{ニックネーム}.md` (template `_TEMPLATE_個体シート.md`) |
| How to run the calculator | `docs\06_リサーチ\90_情報源\ポケスリ数値計算ガイド.md` |
| Driver template | `tools\driver_template.ts` |
| Mechanics / fields / cooking / events notes (46) | `docs\06_リサーチ\00_INDEX.md` → category `_INDEX.md` → note |

## 3. Workflow: evaluate a Pokémon (screenshot or text)
1. Read `評価規定_共通前提.md`. If `ステータス` is `未確定`, ask its questions first (Japanese, all at once), record answers, set `確定`. Never assume defaults silently.
2. If the nickname already has a sheet in `手持ちポケモン\`, reuse its saved values unless premise date, level, evolution or skill level changed.
3. Read the screenshot into the field table of `ポケスリ数値計算ガイド.md` §3-2 (species, level, nature, sub skills Lv10/25/50/70/80, ingredient layout, main skill Lv, ribbon, carry limit, displayed help time). Ask the user to confirm the reading.
4. Copy `tools\driver_template.ts` into `%USERPROFILE%\pokesleep-tool\`, fill the IV + premise, run:
   `npx esbuild <driver>.ts --bundle --platform=node --format=cjs --outfile=<driver>.cjs` then `node <driver>.cjs`.
5. Cross-check `baseFreq` and `carryLimit` against the screenshot; on mismatch, re-check inputs before reporting.
6. Report in Japanese: the main metric for the specialty first (see premises §4), then the rest. State the premises used.
7. Save `手持ちポケモン\{ニックネーム}.md` and add/update one row in `手持ちポケモン一覧.md`.

## 4. Rules
- Never compute daily values by hand (`86400 / freq * rate`); always run the model.
- Do not count partial upgrades: a sub skill unlocked at Lv70 counts only if the user will actually reach Lv70.
- For mechanics questions, read the matching research note first (`00_INDEX.md`). Notes carry check dates; for anything time-sensitive (events, packs, new Pokémon, level caps) verify with the sources in `90_情報源\情報源カタログ.md` and add a dated line to the note.
- New facts learned in conversation go into the matching note with date + source (`公式` / `wiki` / `RaenonX` / `ユーザー実機`).
- Update the calculator monthly or after a game update: `git -C %USERPROFILE%\pokesleep-tool pull` then `npm install --no-audit --no-fund`.
