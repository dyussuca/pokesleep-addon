# Deterministic Agent Setup Guide (`pokesleep-addon` / Native Windows)

> **For the AI agent**: This is an **add-on** for `ai-context-kit`. Follow steps 1 to 6 in order. Discord is NOT required. Do not guess missing paths. Ask the user ONLY for a missing prerequisite install, the Step 4 interview, or the optional Step 5. Reply to the user in Japanese.

---

## Step 1: Preflight (1 Command)

```powershell
powershell -ExecutionPolicy Bypass -File scripts\check_env.ps1
```

- **`MISSING | ai_context`**: STOP. Tell the user (Japanese) to install the base kit first: https://github.com/dyussuca/ai-context-kit — then run this add-on again.
- **`MISSING | git`**: Git for Windows https://git-scm.com/download/win
- **`MISSING | node` / `npm`**: Node.js LTS (v22+) https://nodejs.org/
- **`MISSING | gdrive`**: Google Drive for Desktop https://www.google.com/drive/download/
- Record the Drive root as `<GDRIVE>`. Note `EXISTS | vault`, `EXISTS | pokesleep_tool`, `INFO | addon_discord`.

---

## Step 2: Install the Vault and Register the Add-on (idempotent)

1. Copy `vault\` into `<GDRIVE>\ポケスリ\` **file by file, never overwriting** (keeps the user's sheets and edits; new notes from a newer add-on version are added):
   ```powershell
   $src = (Resolve-Path "vault").Path
   $dst = "<GDRIVE>\ポケスリ"
   Get-ChildItem -Recurse -File $src | ForEach-Object {
       $rel = $_.FullName.Substring($src.Length + 1)
       $to = Join-Path $dst $rel
       if (-not (Test-Path -LiteralPath $to)) {
           New-Item -ItemType Directory -Force -Path (Split-Path $to) | Out-Null
           Copy-Item -LiteralPath $_.FullName -Destination $to
       }
   }
   ```
2. Copy `addon\topics\pokesleep\pokesleep_notes.md` to `<GDRIVE>\ai_context\topics\pokesleep\pokesleep_notes.md` if missing. If `<GDRIVE>` is not `G:\マイドライブ`, replace that string inside the copied file.
3. In `<GDRIVE>\ai_context\index.md`, under `<!-- ADDONS: ... -->`, append (skip if a line containing `(`pokesleep-addon`` exists):
   ```markdown
   - **Pokémon Sleep** (`pokesleep-addon` v1.0): [Pokémon Sleep Add-on](topics/pokesleep/pokesleep_notes.md) — IV evaluation with `nitoyon/pokesleep-tool`, box sheets, 46 mechanics notes in `ポケスリ\`
   ```
4. In `<GDRIVE>\ai_context\agents\antigravity\common.md`, under `<!-- ADDON-RULES: ... -->`, append (skip if the heading exists):
   ```markdown
   ### Add-on: pokesleep-addon
   - Any Pokémon Sleep question or screenshot: read `topics/pokesleep/pokesleep_notes.md` first and follow its workflow. Game data stays in `<GDRIVE>\ポケスリ\`, never in `ai_context`.
   ```
5. In `<GDRIVE>\ai_context\memories\active_summary.md` §Current State, add: `- **Pokémon Sleep**: vault `<GDRIVE>\ポケスリ\`, calculator `%USERPROFILE%\pokesleep-tool` (`topics/pokesleep/pokesleep_notes.md`).`
6. `python "<GDRIVE>\ai_context\scripts\verify.py"` → expect `OK`.

---

## Step 3: Calculator (`nitoyon/pokesleep-tool`) + Smoke Test

```powershell
$tool = "$env:USERPROFILE\pokesleep-tool"
if (-not (Test-Path $tool)) { git clone --depth 1 https://github.com/nitoyon/pokesleep-tool.git $tool }
else { git -C $tool pull --ff-only }
Push-Location $tool
npm install --no-audit --no-fund
Copy-Item "<GDRIVE>\ポケスリ\tools\driver_template.ts" ".\driver_smoke.ts" -Force
npx esbuild driver_smoke.ts --bundle --platform=node --format=cjs --outfile=driver_smoke.cjs --log-level=warning
node driver_smoke.cjs
Remove-Item driver_smoke.ts, driver_smoke.cjs
Pop-Location
```

Expect a 6-line table; the row starting `A げんき81以上固定` shows `helps/day` ≈ `95.2` (checked 2026-12-10 on commit `59b08da`). Ignore `esbuild`/`lefthook` postinstall warnings. If the build fails, report the error to the user; do not patch the tool.

---

## Step 4: Premise Interview (Japanese)

Open `<GDRIVE>\ポケスリ\docs\01_手持ち・厳選\評価規定_共通前提.md`. Ask these at once, and say that 「配布者と同じでいい」 is an allowed answer for any item:

1. げんき: 起きている間ずっと 81 以上を保てている前提でいい？（いいえなら、げんきオールは1日何回くらい？）
2. タップ: 起きている間は何分おき？ 寝ている間もタップする？
3. チーム: おてつだいボーナス持ちは自分以外に何匹いる想定？ いいキャンプチケットは普段使う？
4. レベル: 標準の評価レベルは Lv50 と Lv60 のどっち？ 銀のタネは使う前提にする？
5. こだわり（任意）: 食材得意は AAA だけ？ 採用ラインがあれば教えて。

Write the answers (copy values from `シミュレーション規定_共通前提.md` for 「配布者と同じ」 items, marked `（配布者サンプル）`), set `ステータス` to `確定` and `最終更新` to today.

---

## Step 5 (optional): Discord Channel

Only if `INFO | addon_discord`: ask the user whether to add a `#ポケスリ` channel. If yes, have the user create it in their Discord server and copy its Channel ID (Developer Mode → right-click → Copy Channel ID), then add to `<GDRIVE>\ai_context\topics\environment\channel_contexts.json` → `channels` (skip if an entry with `"topic": "pokesleep"` exists):

```json
"<CH_POKESLEEP_ID>": {
  "name": "ポケスリ",
  "topic": "pokesleep",
  "context": "Pokémon Sleep channel. Read topics/pokesleep/pokesleep_notes.md first and follow its rules."
}
```

The bridge hot-reloads this file; no restart.

---

## Step 6: Handoff Summary (Japanese)

Tell the user:
1. Setup is done; it works from plain Antigravity chat (and from `#ポケスリ` if Step 5 ran).
2. Try: 個体のスクショを貼って「この子を評価して」 / 「Lv60 まで育てる価値ある？」 / 「げんきの仕組みを教えて」 / 「今週のカレーは何を作る？」
3. Evaluated Pokémon are saved as `ポケスリ\手持ちポケモン\{ニックネーム}.md`, so asking again reuses the numbers.
4. Premises can be changed any time: 「評価の前提を変えたい」.
5. The notes are dated; after big game updates, ask 「この情報まだ合ってる？」 and the AI re-checks the sources.
