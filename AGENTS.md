# Contributor instructions

Read the master design and these synchronized docs before changing mechanics. Preserve top-down Android-first twin-stick controls and one authoritative online world. Two-player parties must work without requiring four players. Do not add LAN dependence. Reuse Zodiac identity/friend stores while keeping Sealbound progression/economy isolated.

Keep `data/balance.json` byte-identical to backend `internal/sealbound/balance.json`. Implement gameplay changes in both offline practice and online Go simulation, then validate outcomes. Never accept client damage, inventory balances, item ownership or rewards. Persist critical online mutations before success. Keep account tokens out of URLs/logs. Preserve unrelated user work.

Maintain the twelve required Markdown documents. Distinguish implemented, tested, locally built, deployed and future work. Art must be original, true overhead for world actors, and registered separately from portraits. Use engine-native controls/rendering, not screenshots pretending to be interactive UI.

Run the focused Godot simulation/touch/expansion tests and Go tests/vet. Render and inspect changed game/menu screens. Do not claim mobile readiness from desktop-only checks. Never commit .godot, user secrets, save data, keystores or export credentials. Package output separately from source.

## Mobile refresh 0.3 · 2026-11-28

Android/iOS landscape layout now uses viewport anchors and platform safe insets, including reversed landscape. Player HUD, touch controls and fitted menus were checked at 16:9 phone, notched ultrawide phone and 4:3 tablet dimensions. These are rendered layout tests, not physical device certification.

Gameplay uses cached TileMapLayer paving/inlay/wall layers, a painted 384-unit floor repeat and 128-unit obstacle grid with painted pillar props. Player sprites use 4×4 sheets (four frames each for idle, run, attack and dodge), registered per-frame pivots and AnimatedSprite2D. The five enemy kinds use a 6×5 atlas with idle, moving and attacking frames; attack phase comes from server state. Original stills are retained as source references and excluded from the mobile export. Linear filtering, antialiasing and smooth SVG control plates replace the old primitive presentation.

Player-facing chains read Strike/Burst rather than L/H. Internal recipe grammar remains unchanged. Basic attacks cost 7 stamina or 6 Mage mana; heavy attacks cost 18 stamina or 13 Mage mana. Resource recovery pauses for 0.85s after attacks/casts/dodges, then stamina recovers at 18/s. Basic cooldowns are 0.26s Warrior / 0.32s ranged / 0.48s heavy. Local practice and local movement prediction update at 60Hz; online simulation remains authoritative at 30Hz.

Enemy windups: husk 0.30s, skulk 0.22s, elite 0.48s; chain gap 0.22s; recovery cadence 1.45s normal / 1.85s elite. Moth shots travel at 350 units/s after a 0.36s windup; the boss ring retains 1.05s readable warning. New online adventures receive 60 starting gold. Offline training receives 200 gold, a training-court shortcut and merchant access; purchases explain insufficient gold, sold-out stock and sanctuary restrictions.

Protocol 2 requires the updated client because obstacle geometry and resource rules changed. No rewards can be transferred from training to online play. The new painted launch artwork has a native, skippable 1.8s title animation (1.1s with reduced motion). Android CI builds the APK; no iOS IPA/signing or physical-phone validation is claimed. Voice chat remains outstanding.

## Account and party entry refresh · 2026-11-28

Keep the player entry flow free of backend-domain and adventure-code fields. Reuse existing Zodiac sign-in, registration, guest identity and social endpoints. A signed-in user should reach friends, received invites, new runs and resumable expeditions without signing in again during the same application session. Use roster playable flags: show all nine jobs but keep six Coming soon selections disabled. Preserve clipped responsive containers and keep VFX strictly presentational. Do not infer physical Android/iOS certification or a new backend deployment from these client changes. Voice chat remains unimplemented.
