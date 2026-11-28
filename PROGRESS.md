# Progress · 2026-11-28

Current milestone: playable alpha/vertical slice. Source and new server module have been implemented and tested locally. Online source integrates into the existing Zodiac backend, preserving unrelated uncommitted work. The client is published at https://github.com/lordace-coder/sealbound. Android build 46153862902 passed and produced an APK after enabling ETC2/ASTC texture imports. Backend CI with race detection passed; commit 3d9b64c was pushed to Zodiac main after explicit deployment approval. Live routes were verified on https://game.chainflow.dev, followed by ten successful end-to-end assertions using two Godot clients over HTTPS/WebSocket TLS. Shared play, movement, vault persistence, friends and invites passed. Voice chat is not implemented.

Local validation: Godot simulation checks cover input validation, Way costs, cooldowns, recovery, boss phases, absent rewards, Seals and save round trip. Touch checks use synthesized independent fingers. Expansion checks cover combos, waves and inventory. Rendering captures exercise combat, darkness, boss, bag, vault, merchant and Ways. Go tests cover authoritative combat, two-client snapshots/reconnect, shared existing auth, Postgres leases/revisions, inventory duplication/ownership and friend invite permissions. Run logs and final validation outcome are recorded in the accompanying build notes.

Material limitations: Android APK built on GitHub, but no physical mobile test or iOS build; full snapshots and basic prediction; basic sprite-sheet animation; placeholder enemy/world art; 18 skills shown as rank paths rather than rich per-skill specialization graphs; no completed endless authored campaign. Broader master-spec items remain explicitly in DEVELOPMENT_ROADMAP.md.

## Mobile refresh 0.3 · 2026-11-28

Android/iOS landscape layout now uses viewport anchors and platform safe insets, including reversed landscape. Player HUD, touch controls and fitted menus were checked at 16:9 phone, notched ultrawide phone and 4:3 tablet dimensions. These are rendered layout tests, not physical device certification.

Gameplay uses cached TileMapLayer paving/inlay/wall layers, a painted 384-unit floor repeat and 128-unit obstacle grid with painted pillar props. Player sprites use 4×4 sheets (four frames each for idle, run, attack and dodge), registered per-frame pivots and AnimatedSprite2D. The five enemy kinds use a 6×5 atlas with idle, moving and attacking frames; attack phase comes from server state. Original stills are retained as source references and excluded from the mobile export. Linear filtering, antialiasing and smooth SVG control plates replace the old primitive presentation.

Player-facing chains read Strike/Burst rather than L/H. Internal recipe grammar remains unchanged. Basic attacks cost 7 stamina or 6 Mage mana; heavy attacks cost 18 stamina or 13 Mage mana. Resource recovery pauses for 0.85s after attacks/casts/dodges, then stamina recovers at 18/s. Basic cooldowns are 0.26s Warrior / 0.32s ranged / 0.48s heavy. Local practice and local movement prediction update at 60Hz; online simulation remains authoritative at 30Hz.

Enemy windups: husk 0.30s, skulk 0.22s, elite 0.48s; chain gap 0.22s; recovery cadence 1.45s normal / 1.85s elite. Moth shots travel at 350 units/s after a 0.36s windup; the boss ring retains 1.05s readable warning. New online adventures receive 60 starting gold. Offline training receives 200 gold, a training-court shortcut and merchant access; purchases explain insufficient gold, sold-out stock and sanctuary restrictions.

Protocol 2 requires the updated client because obstacle geometry and resource rules changed. No rewards can be transferred from training to online play. The new painted launch artwork has a native, skippable 1.8s title animation (1.1s with reduced motion). Android CI builds the APK; no iOS IPA/signing or physical-phone validation is claimed. Voice chat remains outstanding.

Mobile refresh release: client d17c5a4 pushed. Rules tests and Android APK job passed in https://github.com/lordace-coder/sealbound/actions/runs/46158720164 . Backend 092c8515 passed CI and was pushed after explicit PR #2 approval; live rollout was verified with protocol 2 and two actual Godot clients. Mobile layout29 + animation11 + touch6 regression checks passed locally, plus two-client online checks.

Final mobile build 4570446 passed both Rules tests and Android APK jobs: https://github.com/lordace-coder/sealbound/actions/runs/46158966635 . Backend 092c8515 is live; shared movement, vault, friends and invites passed again over HTTPS/WSS. No artifact download was performed. Physical Android/iOS device testing remains outstanding.

## Account and party entry refresh · 2026-11-28

Current client work replaces the exposed domain/adventure-code form with normal sign-in, account creation and guest play. Signed-in identity is reused in memory; friends, requests, direct invites and resumable expeditions appear in the party lobby. HeroSelect lists nine jobs with only the implemented three enabled. Distinct VFX are presentation-only. Integration validation and build/deployment results must be recorded by the parent task after its checks; this note does not claim a new hosted deployment, physical-device certification or voice chat.

Local validation: hero layout 15, mobile 29, simulation 22, touch 6, expansion 16, animation 11 checks passed headlessly. Hero cards fit phone, notched wide-phone and tablet safe areas; scrolling reaches the final roster card. Sign-in component and lobby layout checks passed. No visible game window was opened or closed for this validation. Android export version is now 0.3.1-mobile-alpha (code 2).

Release 798ab08 pushed to main. Rules tests and Android APK both passed: https://github.com/lordace-coder/sealbound/actions/runs/46163691870 . No APK download or visible game test window was used. Headless two-client social flow passed 10 checks against the isolated local backend. The shared hosted backend was unchanged.
