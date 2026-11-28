# Game design

Sealbound follows raiders descending a drowned belfry, gathering forbidden Ways to silence the Hollow Choir. Warm bronze bells, teal soul-light and worn pilgrim gear establish its identity. Exploration and deliberate manual combat lead the experience.

Implemented loop: choose Warrior/Archer/Mage, enter a sanctuary, learn and equip skills, explore a large court, defeat finite reinforcement waves, collect equipment and supplies, clear darkness/elite courts, defeat a three-phase boss, ascend to a harder floor. Up to four players share the same expedition; two-player parties are first-class. Enemy health scales by connected party size when spawned.

Each court spans 2400×1470 units. A following camera preserves character scale, a minimap supports navigation, and pillars create approach choices. Layouts are authored; this alpha repeats the same floor sequence with scaling rather than generating an endless authored campaign.

Three Seals permit three recoveries. The fourth wipe archives the adventure. Recovery preserves level and learned skills, restores 65% health, adds fatigue and loses 25% carried gold. There is no reload-to-reverse-death online. Absent members earn no experience. Vault contents are bound to the same adventure and do not survive its permanent end.

Not implemented: competitive modes, an explorable social hub, full nine starting classes, procedural floor generation, voice chat, crafting/cooking, quest chains, distinctive legendary item behaviors and advanced account recovery and profile management. These remain roadmap work, not hidden completed features.

## Mobile refresh 0.3 · 2026-11-28

Android/iOS landscape layout now uses viewport anchors and platform safe insets, including reversed landscape. Player HUD, touch controls and fitted menus were checked at 16:9 phone, notched ultrawide phone and 4:3 tablet dimensions. These are rendered layout tests, not physical device certification.

Gameplay uses cached TileMapLayer paving/inlay/wall layers, a painted 384-unit floor repeat and 128-unit obstacle grid with painted pillar props. Player sprites use 4×4 sheets (four frames each for idle, run, attack and dodge), registered per-frame pivots and AnimatedSprite2D. The five enemy kinds use a 6×5 atlas with idle, moving and attacking frames; attack phase comes from server state. Original stills are retained as source references and excluded from the mobile export. Linear filtering, antialiasing and smooth SVG control plates replace the old primitive presentation.

Player-facing chains read Strike/Burst rather than L/H. Internal recipe grammar remains unchanged. Basic attacks cost 7 stamina or 6 Mage mana; heavy attacks cost 18 stamina or 13 Mage mana. Resource recovery pauses for 0.85s after attacks/casts/dodges, then stamina recovers at 18/s. Basic cooldowns are 0.26s Warrior / 0.32s ranged / 0.48s heavy. Local practice and local movement prediction update at 60Hz; online simulation remains authoritative at 30Hz.

Enemy windups: husk 0.30s, skulk 0.22s, elite 0.48s; chain gap 0.22s; recovery cadence 1.45s normal / 1.85s elite. Moth shots travel at 350 units/s after a 0.36s windup; the boss ring retains 1.05s readable warning. New online adventures receive 60 starting gold. Offline training receives 200 gold, a training-court shortcut and merchant access; purchases explain insufficient gold, sold-out stock and sanctuary restrictions.

Protocol 2 requires the updated client because obstacle geometry and resource rules changed. No rewards can be transferred from training to online play. The new painted launch artwork has a native, skippable 1.8s title animation (1.1s with reduced motion). Android CI builds the APK; no iOS IPA/signing or physical-phone validation is claimed. Voice chat remains outstanding.

## Account and party entry refresh · 2026-11-28

The entry flow now uses normal email/password sign-in, account creation or guest play. A signed-in party lobby shows existing friends, requests and dungeon invites, plus new/resumable expeditions. Backend addresses and adventure codes are not part of the sign-in screen. Hero selection lists all nine jobs; Warrior, Archer and Mage are playable, while the other six are explicitly marked Coming soon. Combat VFX distinguish attacks and status effects without changing game rules.
