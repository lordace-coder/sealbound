# Asset registry

Original AI-generated images created during this task with the imagegen skill. No third-party game artwork is included. Full production animation is not implied.

| File | Role | Treatment |
|---|---|---|
| assets/hollow-choir.png | Title backdrop | Static illustration |
| assets/portrait-warrior.png | Menu portrait only | Static illustration |
| assets/portrait-archer.png | Menu portrait only | Static illustration |
| assets/portrait-mage.png | Menu portrait only | Static illustration |
| assets/warrior.png | Transparent true overhead world actor | Rotation pivot (0.39,0.51), width 116 world units, procedural bob/recoil/dodge trail |
| assets/archer.png | Transparent true overhead world actor | Rotation pivot (0.39,0.51), width 116 world units, procedural bob/recoil/dodge trail |
| assets/mage.png | Transparent true overhead world actor | Rotation pivot (0.39,0.51), width 116 world units, procedural bob/recoil/dodge trail |

`assets/icon.svg` is an original code-native bell icon. Runtime floor/pillars, enemy placeholders, item icons, skill links and telegraphs are original Godot drawing code. Generated images use linear filtering; alpha transparency is preserved. The player sprites are individual frames, not sprite sheets.

## Generation briefs

Title: original drowned bronze belfry and fractured bell entity, solemn painterly fantasy, teal soul-light, architecture readable behind title UI, widescreen, no text or watermark.

Portrait series: original adult pilgrim raiders, compact stylized proportions, worn ivory/bronze cleaver fighter; moss-green archer with reed bow; indigo hooded mage with teal tuning staff. Clean isolated silhouettes on transparent background, consistent painterly material language.

Overhead series: edit each corresponding portrait reference into a strict directly-above 2D game sprite. Show hood/crown, shoulders, arms and class weapon; face is not visible. Character faces right; no horizon, side view or front-facing torso. Transparent background, one complete character, consistent scale, compact readable silhouette, no text/grid.

These are recorded reproducible briefs for the delivered assets. The generated-image tool retained source files in its session image directory; assets here are the runtime copies.

## Raster dimensions

- archer.png: 1354 × 1161 pixels.
- hollow-choir.png: 1672 × 941 pixels.
- mage.png: 1355 × 1161 pixels.
- portrait-archer.png: 1254 × 1254 pixels.
- portrait-mage.png: 1254 × 1254 pixels.
- portrait-warrior.png: 1254 × 1254 pixels.
- warrior.png: 1355 × 1161 pixels.

## Mobile runtime assets 0.3

| Asset | Size | Source | Use |
|---|---|---|---|
| painted-floor.png | 1254×1254 | exec-d89291db-419e-48dc-aed1-f7c4c26d1d5d.png | painted environment / launch art |
| painted-pillar.png | 1254×1254 | exec-218a28d0-6437-4a53-adcb-e67bf48ec473.png | painted environment / launch art |
| warrior-frames.png | 1254×1254 | exec-67f82d30-56bb-4a16-901b-061b02052f87.png | 4×4 idle/run/attack/dodge frames |
| archer-frames.png | 1254×1254 | exec-c0dd1fc5-8c8f-4cdb-9f4c-74b3992bf834.png | 4×4 idle/run/attack/dodge frames |
| mage-frames.png | 1247×1261 | exec-52377005-ad3b-4ea8-a882-b21e0d2e13e6.png | 4×4 idle/run/attack/dodge frames |
| enemy-frames.png | 1374×1145 | exec-b27674a7-eb60-4458-9d7a-c4e8349570f6.png | 6×5 enemy atlas |
| launch-art.png | 1672×941 | exec-1a35163f-0134-4eba-b859-a3a00b97d20c.png | painted environment / launch art |

Player sheets use their existing overhead identity as reference, strict directly-above camera facing right, four equal columns/four rows, consistent silhouettes and transparent padding. Rows: idle, run, attack, dodge. Enemy sheet: six columns/five rows, one enemy kind per row; columns idle, move A, move B, windup, strike, recovery. Runtime alpha threshold removes residual low-alpha background from enemy cells. Per-frame hood registration in data/animation_pivots.json was calculated with read-only image analysis; no image pixels were edited.

Floor brief: seamless top-down fitted slate, broad smooth painted planes, navy/teal/bronze, subtle moss, no props/text/pixel art. Pillar brief: one strict overhead octagonal slate cap with concentric bronze inlay and teal center, transparent background. Launch brief: original cinematic painterly three-raider battle against a shattered bronze bell, teal soul-light, antique-gold rune arcs, calm dark left space for native text, no baked UI or letters. All generated through built-in imagegen.

assets/action-disc.svg, inlay-tile.svg and wall-tile.svg are original code-native vector assets. assets/fonts/Title.ttf is Cinzel from the existing Zodiac font assets, distributed under the included SIL Open Font License (assets/fonts/OFL.txt). The launch title is rendered natively for crisp text.

## Account and party entry refresh · 2026-11-28

`SigninScreen`, `PartyLobby`, `HeroSelect` and `CombatVFX` are code-native UI/presentation assets. They reuse registered portraits, fonts, colors and runtime textures. This account/social/roster/VFX pass introduces no new generated raster artwork. Roster cards for unreleased starting jobs are labeled Coming soon rather than presented as playable characters.
