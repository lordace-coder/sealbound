# Development roadmap

Completed vertical-slice scope: Android-style twin sticks and independent action fingers; three overhead player assets and portraits; manual combat, four active slots, nine Ways/18 skills; 36 class combo recipes; large court camera/minimap; finite reinforcement waves and enemy chains; a three-phase boss; loot equipment and armor stats; bag comparison/filter/sort; adventure vault and bounded merchant; three-Seal wipes; practice save/load; isolated online module with shared Zodiac auth/friends and two-client tests.

Next release gates: deploy the reviewed backend module, install and test the GitHub-built Android APK, test two physical devices over the Internet, profile frame time/battery/bandwidth on modest phones, test packet loss/reconnect under combat, and finish animated enemy/environment art. Desktop visual QA and synthesized touch tests do not substitute for these gates.

Subsequent systems: deeper per-skill specialization forks and prerequisites; combo unlock rewards from exploration/bosses; many authored floor themes/encounter variants and elite modifiers; legendary equipment mechanics; party item sharing; crafting/cooking; full nine starting jobs; secure account upgrades and recovery UI; friend presence and notification UX; matchmaking, competitive modes, voice and accessibility expansion.

Do not call this production-ready until platform packaging, remote multi-device tests, persistence recovery, moderation, profiling and art/UX gates pass.

## Mobile refresh 0.3 · 2026-11-28

Android/iOS landscape layout now uses viewport anchors and platform safe insets, including reversed landscape. Player HUD, touch controls and fitted menus were checked at 16:9 phone, notched ultrawide phone and 4:3 tablet dimensions. These are rendered layout tests, not physical device certification.

Gameplay uses cached TileMapLayer paving/inlay/wall layers, a painted 384-unit floor repeat and 128-unit obstacle grid with painted pillar props. Player sprites use 4×4 sheets (four frames each for idle, run, attack and dodge), registered per-frame pivots and AnimatedSprite2D. The five enemy kinds use a 6×5 atlas with idle, moving and attacking frames; attack phase comes from server state. Original stills are retained as source references and excluded from the mobile export. Linear filtering, antialiasing and smooth SVG control plates replace the old primitive presentation.

Player-facing chains read Strike/Burst rather than L/H. Internal recipe grammar remains unchanged. Basic attacks cost 7 stamina or 6 Mage mana; heavy attacks cost 18 stamina or 13 Mage mana. Resource recovery pauses for 0.85s after attacks/casts/dodges, then stamina recovers at 18/s. Basic cooldowns are 0.26s Warrior / 0.32s ranged / 0.48s heavy. Local practice and local movement prediction update at 60Hz; online simulation remains authoritative at 30Hz.

Enemy windups: husk 0.30s, skulk 0.22s, elite 0.48s; chain gap 0.22s; recovery cadence 1.45s normal / 1.85s elite. Moth shots travel at 350 units/s after a 0.36s windup; the boss ring retains 1.05s readable warning. New online adventures receive 60 starting gold. Offline training receives 200 gold, a training-court shortcut and merchant access; purchases explain insufficient gold, sold-out stock and sanctuary restrictions.

Protocol 2 requires the updated client because obstacle geometry and resource rules changed. No rewards can be transferred from training to online play. The new painted launch artwork has a native, skippable 1.8s title animation (1.1s with reduced motion). Android CI builds the APK; no iOS IPA/signing or physical-phone validation is claimed. Voice chat remains outstanding.

## Account and party entry refresh · 2026-11-28

The client now has normal sign-in/signup/guest entry, a direct friends/invites/resume lobby, a clipped nine-job roster with six Coming soon entries, and distinct combat VFX. Remaining gates include final integrated account/social tests and physical Android/iOS usability checks. Rich account recovery/profile management, six additional playable starting jobs, expanded content and voice chat remain outstanding. No new device certification or backend deployment is claimed by this entry-flow change.
