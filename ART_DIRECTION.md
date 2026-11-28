# Art direction

Original drowned-belfry setting, painterly bronze/pale cloth/teal soul-light, compact readable raiders and a distant fractured bell. Front/three-quarter portraits belong to selection, identity and codex UI. They are never treated as walk-cycle sprites.

The three playable characters have separate transparent overhead bitmap assets. Each depicts a hood, shoulders, arms and weapon from above. Runtime rotates around a normalized hood pivot, applies walking bob, attack recoil, slash effects and dodge trails. These are source reference images; mobile runtime now uses registered sprite-sheet frames. Gameplay sprites remain distinct from portraits.

World floor, pillars, water motifs, telegraphs, HUD, item icons and skill links are code-native. No UI screenshot is used as a game screen. Item icons use original vector drawing at runtime. Teal indicates party skills, red danger, bronze gear/value and purple rare items. Text and shapes supplement color.

Remaining art work: articulated character animation, enemy sprites, themed dungeon tiles/props, more expressive boss art, coherent impact effects and Android readability/performance QA. Current mixed player bitmap and procedural enemy/world quality is an acknowledged alpha limitation.

## Mobile refresh 0.3 · 2026-11-28

Android/iOS landscape layout now uses viewport anchors and platform safe insets, including reversed landscape. Player HUD, touch controls and fitted menus were checked at 16:9 phone, notched ultrawide phone and 4:3 tablet dimensions. These are rendered layout tests, not physical device certification.

Gameplay uses cached TileMapLayer paving/inlay/wall layers, a painted 384-unit floor repeat and 128-unit obstacle grid with painted pillar props. Player sprites use 4×4 sheets (four frames each for idle, run, attack and dodge), registered per-frame pivots and AnimatedSprite2D. The five enemy kinds use a 6×5 atlas with idle, moving and attacking frames; attack phase comes from server state. Original stills are retained as source references and excluded from the mobile export. Linear filtering, antialiasing and smooth SVG control plates replace the old primitive presentation.

Player-facing chains read Strike/Burst rather than L/H. Internal recipe grammar remains unchanged. Basic attacks cost 7 stamina or 6 Mage mana; heavy attacks cost 18 stamina or 13 Mage mana. Resource recovery pauses for 0.85s after attacks/casts/dodges, then stamina recovers at 18/s. Basic cooldowns are 0.26s Warrior / 0.32s ranged / 0.48s heavy. Local practice and local movement prediction update at 60Hz; online simulation remains authoritative at 30Hz.

Enemy windups: husk 0.30s, skulk 0.22s, elite 0.48s; chain gap 0.22s; recovery cadence 1.45s normal / 1.85s elite. Moth shots travel at 350 units/s after a 0.36s windup; the boss ring retains 1.05s readable warning. New online adventures receive 60 starting gold. Offline training receives 200 gold, a training-court shortcut and merchant access; purchases explain insufficient gold, sold-out stock and sanctuary restrictions.

Protocol 2 requires the updated client because obstacle geometry and resource rules changed. No rewards can be transferred from training to online play. The new painted launch artwork has a native, skippable 1.8s title animation (1.1s with reduced motion). Android CI builds the APK; no iOS IPA/signing or physical-phone validation is claimed. Voice chat remains outstanding.

## Account and party entry refresh · 2026-11-28

Account, party and hero screens use native controls in the bronze/teal menu style. Forms contain player-facing account fields, without deployment addresses. Hero cards sit in a clipped, responsive scrolling roster so portraits and buttons remain within the panel. The dedicated VFX layer adds distinct spell/attack/status presentation to the painted dungeon; it does not replace authoritative telegraphs with unrelated decorative footprints.
