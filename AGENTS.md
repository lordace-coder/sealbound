# Contributor instructions

Read the master design and these synchronized docs before changing mechanics. Preserve top-down Android-first twin-stick controls and one authoritative online world. Two-player parties must work without requiring four players. Do not add LAN dependence. Reuse Zodiac identity/friend stores while keeping Sealbound progression/economy isolated.

Keep `data/balance.json` byte-identical to backend `internal/sealbound/balance.json`. Implement gameplay changes in both offline practice and online Go simulation, then validate outcomes. Never accept client damage, inventory balances, item ownership or rewards. Persist critical online mutations before success. Keep account tokens out of URLs/logs. Preserve unrelated user work.

Maintain the twelve required Markdown documents. Distinguish implemented, tested, locally built, deployed and future work. Art must be original, true overhead for world actors, and registered separately from portraits. Use engine-native controls/rendering, not screenshots pretending to be interactive UI.

Run the focused Godot simulation/touch/expansion tests and Go tests/vet. Render and inspect changed game/menu screens. Do not claim mobile readiness from desktop-only checks. Never commit .godot, user secrets, save data, keystores or export credentials. Package output separately from source.
