# Monster design

Cantor husks pursue and commit to a three-strike advancing chain. Reed Knives approach with an angled flank and commit to two strikes. Glass Moths keep distance and wind up a staggered three-projectile fan. Tithe Collectors use wider, stronger three-hit ground chains. Targets must be alive, connected, within detection range and visible through obstacle checks. Lost targets leave a 2.5-second memory; enemies follow that last known position, not hidden player input. This alpha has pursuit/flank/kite behavior rather than a complete patrol or squad system.

Combat and darkness courts each have three waves; elite courts have two. The sanctuary has none and the boss court has one initial encounter plus phase summons. Six seconds after a wave is cleared, the next authored pack respawns. The gate only opens after the final wave. Revisiting a cleared court does not farm fresh rewards. Enemies are spread among authored court positions. Map warning and minimap aid repositioning.

Spawn health multiplier is 1 + .55×(online party size−1) + .22×(floor−1). Normal enemy combo damage increases by 12% per floor. The Hollow Choir changes phase below 66% and 33% health, summons helpers, and cycles targeted circles, a death ring with a safe center, and projectile fans. Some boss damage values currently remain fixed across floors.

Enemy art now uses the overhead sprite atlas and server-phased animation. Attacks and hit zones are functional, but a full overhead enemy animation set, richer telegraph language, patrol routes, squad roles and many distinct bosses remain outstanding.

## Mobile refresh 0.3 · 2026-11-28

Android/iOS landscape layout now uses viewport anchors and platform safe insets, including reversed landscape. Player HUD, touch controls and fitted menus were checked at 16:9 phone, notched ultrawide phone and 4:3 tablet dimensions. These are rendered layout tests, not physical device certification.

Gameplay uses cached TileMapLayer paving/inlay/wall layers, a painted 384-unit floor repeat and 128-unit obstacle grid with painted pillar props. Player sprites use 4×4 sheets (four frames each for idle, run, attack and dodge), registered per-frame pivots and AnimatedSprite2D. The five enemy kinds use a 6×5 atlas with idle, moving and attacking frames; attack phase comes from server state. Original stills are retained as source references and excluded from the mobile export. Linear filtering, antialiasing and smooth SVG control plates replace the old primitive presentation.

Player-facing chains read Strike/Burst rather than L/H. Internal recipe grammar remains unchanged. Basic attacks cost 7 stamina or 6 Mage mana; heavy attacks cost 18 stamina or 13 Mage mana. Resource recovery pauses for 0.85s after attacks/casts/dodges, then stamina recovers at 18/s. Basic cooldowns are 0.26s Warrior / 0.32s ranged / 0.48s heavy. Local practice and local movement prediction update at 60Hz; online simulation remains authoritative at 30Hz.

Enemy windups: husk 0.30s, skulk 0.22s, elite 0.48s; chain gap 0.22s; recovery cadence 1.45s normal / 1.85s elite. Moth shots travel at 350 units/s after a 0.36s windup; the boss ring retains 1.05s readable warning. New online adventures receive 60 starting gold. Offline training receives 200 gold, a training-court shortcut and merchant access; purchases explain insufficient gold, sold-out stock and sanctuary restrictions.

Protocol 2 requires the updated client because obstacle geometry and resource rules changed. No rewards can be transferred from training to online play. The new painted launch artwork has a native, skippable 1.8s title animation (1.1s with reduced motion). Android CI builds the APK; no iOS IPA/signing or physical-phone validation is claimed. Voice chat remains outstanding.

## Account and party entry refresh · 2026-11-28

Enemy danger circles/rings and projectile effects now use the dedicated presentation layer. Their visible timing and footprints read the same authoritative zone/projectile state as combat resolution. This client presentation update adds no new enemy AI, damage rule or respawn behavior.
