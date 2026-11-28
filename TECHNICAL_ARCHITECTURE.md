# Technical architecture

The Godot 4 client separates presentation (`world_view.gd`), UI/input (`game.gd`, touch controls), offline simulation (`simulation.gd`), combo and inventory rules, persistence and online transport. Online never ticks the local enemy simulation. It receives server state and predicts only its own movement. Camera transforms apply to world rendering; the HUD stays fixed.

The Go package `internal/sealbound` is the online bounded context. It owns input validation, combat, enemy behavior, spawns, loot, progression and inventory. `/v1/sealbound/` is mounted in the existing Zodiac HTTP server. Existing authentication and social stores remain shared; economy and dungeon progress use independent adventure JSON and invite tables. The module can later move behind the same identity interface into another service.

Migrations 015 and 016 add adventures/leases and dungeon invites. A database lease prevents two instances owning the same simulation. Save uses revision compare-and-swap. Critical mutations persist before broadcasting; persistence failure stops the instance. The model currently stores a complete world snapshot, not an event journal.

Shared balance data contains jobs, skills, monsters, layouts, shop offers and 36 combo recipes. Client/server copies must remain identical. Some timing/rule values remain duplicated in Go; consolidating every rule is roadmap work. Schema version is 1; production migrations for future snapshot changes need explicit version handling.

## Mobile refresh 0.3 · 2026-11-28

Android/iOS landscape layout now uses viewport anchors and platform safe insets, including reversed landscape. Player HUD, touch controls and fitted menus were checked at 16:9 phone, notched ultrawide phone and 4:3 tablet dimensions. These are rendered layout tests, not physical device certification.

Gameplay uses cached TileMapLayer paving/inlay/wall layers, a painted 384-unit floor repeat and 128-unit obstacle grid with painted pillar props. Player sprites use 4×4 sheets (four frames each for idle, run, attack and dodge), registered per-frame pivots and AnimatedSprite2D. The five enemy kinds use a 6×5 atlas with idle, moving and attacking frames; attack phase comes from server state. Original stills are retained as source references and excluded from the mobile export. Linear filtering, antialiasing and smooth SVG control plates replace the old primitive presentation.

Player-facing chains read Strike/Burst rather than L/H. Internal recipe grammar remains unchanged. Basic attacks cost 7 stamina or 6 Mage mana; heavy attacks cost 18 stamina or 13 Mage mana. Resource recovery pauses for 0.85s after attacks/casts/dodges, then stamina recovers at 18/s. Basic cooldowns are 0.26s Warrior / 0.32s ranged / 0.48s heavy. Local practice and local movement prediction update at 60Hz; online simulation remains authoritative at 30Hz.

Enemy windups: husk 0.30s, skulk 0.22s, elite 0.48s; chain gap 0.22s; recovery cadence 1.45s normal / 1.85s elite. Moth shots travel at 350 units/s after a 0.36s windup; the boss ring retains 1.05s readable warning. New online adventures receive 60 starting gold. Offline training receives 200 gold, a training-court shortcut and merchant access; purchases explain insufficient gold, sold-out stock and sanctuary restrictions.

Protocol 2 requires the updated client because obstacle geometry and resource rules changed. No rewards can be transferred from training to online play. The new painted launch artwork has a native, skippable 1.8s title animation (1.1s with reduced motion). Android CI builds the APK; no iOS IPA/signing or physical-phone validation is claimed. Voice chat remains outstanding.

## Account and party entry refresh · 2026-11-28

`SigninScreen` emits account intents to `OnlineSession`; transport retains the hosted address internally. Signed-in account identity and session token are cached in memory while the application runs, so opening the party lobby does not ask for credentials again. The existing guest device identity remains in its local configuration file. `PartyLobby` presents social/adventure data and emits invite, join, search and resume intents. `HeroSelect` uses clipped scrolling and playable flags. `CombatVFX` draws shared authoritative state and never owns combat outcomes.
