# Security

The online server owns all damage, rewards, levels, equipment, prices, stock and inventory mutations. Clients send intent, not outcomes. Inputs reject nonfinite vectors, oversized movement, stale sequence numbers and unauthorized players. Socket hello timeout, read-size limit, input rate limit and chat throttling constrain traffic. TLS is required except explicit development loopback. Auth tokens stay in memory; guest device secrets stay in the platform user-data folder and are never printed in logs.

Existing Zodiac account authentication/session expiry is reused. Logout revokes matching live sockets and sessions are rechecked periodically. Existing friend request authorization and exact friend-code lookup are reused. Invite SQL checks accepted friendship and sender's adventure membership. No public account/email enumeration is added by the new friends endpoint.

Inventory actions execute under the room lock, require sanctuary, validate ownership, cap quantity/capacity and stock, and deduct server prices. Equipped gear cannot be sold by bag-ID reuse. Item transfer removes the source before its next successful use; duplicate deposit/withdraw is rejected. Critical mutation is persisted before success acknowledgment. Save lease ownership and revision checks reject stale instances. Database errors stop affected instances instead of continuing a rollbackable world.

Offline practice saves are editable local files, not trusted online progression. They never import into online adventures. Adventure vaults cannot transfer rewards between runs. Production load testing, abuse moderation/block lists, snapshot schema upgrades, mobile secure credential storage and account recovery UX remain required. This is an alpha and is not a security certification.

## Mobile refresh 0.3 · 2026-11-28

Android/iOS landscape layout now uses viewport anchors and platform safe insets, including reversed landscape. Player HUD, touch controls and fitted menus were checked at 16:9 phone, notched ultrawide phone and 4:3 tablet dimensions. These are rendered layout tests, not physical device certification.

Gameplay uses cached TileMapLayer paving/inlay/wall layers, a painted 384-unit floor repeat and 128-unit obstacle grid with painted pillar props. Player sprites use 4×4 sheets (four frames each for idle, run, attack and dodge), registered per-frame pivots and AnimatedSprite2D. The five enemy kinds use a 6×5 atlas with idle, moving and attacking frames; attack phase comes from server state. Original stills are retained as source references and excluded from the mobile export. Linear filtering, antialiasing and smooth SVG control plates replace the old primitive presentation.

Player-facing chains read Strike/Burst rather than L/H. Internal recipe grammar remains unchanged. Basic attacks cost 7 stamina or 6 Mage mana; heavy attacks cost 18 stamina or 13 Mage mana. Resource recovery pauses for 0.85s after attacks/casts/dodges, then stamina recovers at 18/s. Basic cooldowns are 0.26s Warrior / 0.32s ranged / 0.48s heavy. Local practice and local movement prediction update at 60Hz; online simulation remains authoritative at 30Hz.

Enemy windups: husk 0.30s, skulk 0.22s, elite 0.48s; chain gap 0.22s; recovery cadence 1.45s normal / 1.85s elite. Moth shots travel at 350 units/s after a 0.36s windup; the boss ring retains 1.05s readable warning. New online adventures receive 60 starting gold. Offline training receives 200 gold, a training-court shortcut and merchant access; purchases explain insufficient gold, sold-out stock and sanctuary restrictions.

Protocol 2 requires the updated client because obstacle geometry and resource rules changed. No rewards can be transferred from training to online play. The new painted launch artwork has a native, skippable 1.8s title animation (1.1s with reduced motion). Android CI builds the APK; no iOS IPA/signing or physical-phone validation is claimed. Voice chat remains outstanding.

## Account and party entry refresh · 2026-11-28

The account screen sends sign-in, registration and guest intents to the existing Zodiac authentication endpoints. It does not accept a user-entered server domain or dungeon code. Session tokens and signed-in identity stay in memory; the guest device secret uses the existing local identity configuration. A visible Invite/Join button never bypasses server friendship, membership, sanctuary, expiry or capacity checks. VFX and roster UI cannot grant damage, inventory or access to unreleased starting jobs.
