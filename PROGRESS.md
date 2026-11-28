# Progress · 2026-11-28

Current milestone: playable alpha/vertical slice. Source and new server module have been implemented and tested locally. Online source integrates into the existing Zodiac backend, preserving unrelated uncommitted work. Production deployment has not been claimed. A healthy existing host does not imply the new routes are live.

Local validation: Godot simulation checks cover input validation, Way costs, cooldowns, recovery, boss phases, absent rewards, Seals and save round trip. Touch checks use synthesized independent fingers. Expansion checks cover combos, waves and inventory. Rendering captures exercise combat, darkness, boss, bag, vault, merchant and Ways. Go tests cover authoritative combat, two-client snapshots/reconnect, shared existing auth, Postgres leases/revisions, inventory duplication/ownership and friend invite permissions. Run logs and final validation outcome are recorded in the accompanying build notes.

Material limitations: no APK/iOS build or physical mobile test; full snapshots and basic prediction; static procedural character animation; placeholder enemy/world art; 18 skills shown as rank paths rather than rich per-skill specialization graphs; no completed endless authored campaign. Broader master-spec items remain explicitly in DEVELOPMENT_ROADMAP.md.
