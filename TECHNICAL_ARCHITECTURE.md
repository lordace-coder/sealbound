# Technical architecture

The Godot 4 client separates presentation (`world_view.gd`), UI/input (`game.gd`, touch controls), offline simulation (`simulation.gd`), combo and inventory rules, persistence and online transport. Online never ticks the local enemy simulation. It receives server state and predicts only its own movement. Camera transforms apply to world rendering; the HUD stays fixed.

The Go package `internal/sealbound` is the online bounded context. It owns input validation, combat, enemy behavior, spawns, loot, progression and inventory. `/v1/sealbound/` is mounted in the existing Zodiac HTTP server. Existing authentication and social stores remain shared; economy and dungeon progress use independent adventure JSON and invite tables. The module can later move behind the same identity interface into another service.

Migrations 015 and 016 add adventures/leases and dungeon invites. A database lease prevents two instances owning the same simulation. Save uses revision compare-and-swap. Critical mutations persist before broadcasting; persistence failure stops the instance. The model currently stores a complete world snapshot, not an event journal.

Shared balance data contains jobs, skills, monsters, layouts, shop offers and 36 combo recipes. Client/server copies must remain identical. Some timing/rule values remain duplicated in Go; consolidating every rule is roadmap work. Schema version is 1; production migrations for future snapshot changes need explicit version handling.
