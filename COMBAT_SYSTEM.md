# Combat system

Manual twin-stick combat: movement is independent of aiming. A right-stick drag repeatedly performs a basic attack in the chosen direction. A short stationary right-stick tap submits L; Heavy/Focus submits H. Discrete commands advance combos. Holding attack does not automatically complete a combo. L costs 4 resource, H 8, and finishers cost 6 or 12 more. Mages use mana; fighters/archers use stamina. Finite resources and recovery prevent unlimited finishers.

Each starting class has 12 authored patterns, unlocked at levels 1,2,3,4,5,6,7,8,10,12,14,16. Patterns include LLL, LLH, LHL, HLL, LHH, HLH, HHL, HHH and four-step extensions. Continue within 0.85 seconds; early input has a 0.18-second buffer. Recipes support burst damage, root, slow, stun, push/pull, exposed targets, burning damage, dash, shields and healing. Bosses resist root/stun duration and ignore displacement. See balance.json for exact recipes.

Attacks use zones or swept projectile collision. Enemy chains mark multiple future strike locations; committed melee marks remain dangerous after the initial swing. Moth volleys wind up before release and are canceled if the source is dead or stunned at release. Dodging grants 0.22 seconds of invulnerability for 24 stamina with a 0.65-second cooldown. Basic heavy attacks and the discrete H combo input are separate paths.

Four manually equipped active skills coexist with always-on learned passives. Damage, range, arrow counts, protection and support improve with rank. Weapon/charm attack and armor protection apply to authoritative combat. Armor protection caps at 30%. Rest clears full fatigue in approximately 15 seconds; movement, attacks and damage interrupt rest. Resurrection requires a nearby ally, a Soul Thread, three uninterrupted seconds and a living rescuer.

Combos currently unlock through adventure levels. Boss-scroll drops, per-skill specialization forks, player-authored combos, cross-Way combo synthesis and advanced cancel rules remain future work.

## Mobile refresh 0.3 · 2026-11-28

Android/iOS landscape layout now uses viewport anchors and platform safe insets, including reversed landscape. Player HUD, touch controls and fitted menus were checked at 16:9 phone, notched ultrawide phone and 4:3 tablet dimensions. These are rendered layout tests, not physical device certification.

Gameplay uses cached TileMapLayer paving/inlay/wall layers, a painted 384-unit floor repeat and 128-unit obstacle grid with painted pillar props. Player sprites use 4×4 sheets (four frames each for idle, run, attack and dodge), registered per-frame pivots and AnimatedSprite2D. The five enemy kinds use a 6×5 atlas with idle, moving and attacking frames; attack phase comes from server state. Original stills are retained as source references and excluded from the mobile export. Linear filtering, antialiasing and smooth SVG control plates replace the old primitive presentation.

Player-facing chains read Strike/Burst rather than L/H. Internal recipe grammar remains unchanged. Basic attacks cost 7 stamina or 6 Mage mana; heavy attacks cost 18 stamina or 13 Mage mana. Resource recovery pauses for 0.85s after attacks/casts/dodges, then stamina recovers at 18/s. Basic cooldowns are 0.26s Warrior / 0.32s ranged / 0.48s heavy. Local practice and local movement prediction update at 60Hz; online simulation remains authoritative at 30Hz.

Enemy windups: husk 0.30s, skulk 0.22s, elite 0.48s; chain gap 0.22s; recovery cadence 1.45s normal / 1.85s elite. Moth shots travel at 350 units/s after a 0.36s windup; the boss ring retains 1.05s readable warning. New online adventures receive 60 starting gold. Offline training receives 200 gold, a training-court shortcut and merchant access; purchases explain insufficient gold, sold-out stock and sanctuary restrictions.

Protocol 2 requires the updated client because obstacle geometry and resource rules changed. No rewards can be transferred from training to online play. The new painted launch artwork has a native, skippable 1.8s title animation (1.1s with reduced motion). Android CI builds the APK; no iOS IPA/signing or physical-phone validation is claimed. Voice chat remains outstanding.

## Account and party entry refresh · 2026-11-28

`CombatVFX` now gives projectiles, strike arcs, zones, summons and status effects distinct visual treatment. Fire/burning, control effects, exposure/knockback, pulling and enemy danger have distinguishable colors and shapes. This is presentation only: damage, collision radii, telegraph delays and lifetimes still come from the shared simulation. Reduced-flash and effect-count limits continue to apply.
