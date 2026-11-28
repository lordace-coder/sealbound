# Online multiplayer

No LAN hosting path. The client targets https://game.chainflow.dev and reuses Zodiac guest/email login. A local loopback URL is accepted for development tests only. WebSocket `/v1/sealbound/play` takes a protocol-2 hello with the auth token in its body, never the URL. Server room capacity is four, with no minimum beyond one. Two players can create, join, fight and reconnect.

One room simulation ticks at 30 Hz and publishes snapshots at 15 Hz. It serializes each snapshot once and distributes the identical bytes to all room clients. Enemies, aggro, zones, projectiles, HP, respawns, loot and wave numbers therefore come from one authority. Local interpolation can make rendered positions differ briefly under latency; decisions do not diverge into separate client AI worlds. A two-client test compares enemy/zone/wave state at a matching revision.

Joining a new party uses a friend invitation carrying the private 128-bit adventure identifier; the server still requires sanctuary and available capacity. Returning original members retain their build. Disconnects stop rewarding absent members. Original member state is stored in the adventure. Reconnect does not create a new character. The alpha uses full snapshots and basic movement reconciliation; lag compensation, low-bandwidth delta snapshots, region matchmaking and hostile-network/load tests remain open.

Friends reuse Zodiac's existing friendships, requests and ZD-XXXXXX codes. The module adapts the existing social store, rather than creating a second friend graph. Accept/decline/remove and existing contacts work across games. Only accepted friends can receive an expedition invite; the sender must belong to an active adventure at its sanctuary. Invites expire in 15 minutes and disappear if the friendship is removed. Join still validates sanctuary and capacity. Invites are fetched on refresh, not pushed as real-time notifications.

Backend tests: `go test ./...` and `go vet ./...`. Set `SEALBOUND_TEST_DATABASE_URL` to an isolated PostgreSQL test database to exercise real existing auth, friendships, leases and save revisions. General Zodiac DB tests use their separate `TEST_DATABASE_URL`; do not point either variable at production. Local tests used PostgreSQL port 55473 and test databases independent of the user's existing database.

## Mobile refresh 0.3 · 2026-11-28

Android/iOS landscape layout now uses viewport anchors and platform safe insets, including reversed landscape. Player HUD, touch controls and fitted menus were checked at 16:9 phone, notched ultrawide phone and 4:3 tablet dimensions. These are rendered layout tests, not physical device certification.

Gameplay uses cached TileMapLayer paving/inlay/wall layers, a painted 384-unit floor repeat and 128-unit obstacle grid with painted pillar props. Player sprites use 4×4 sheets (four frames each for idle, run, attack and dodge), registered per-frame pivots and AnimatedSprite2D. The five enemy kinds use a 6×5 atlas with idle, moving and attacking frames; attack phase comes from server state. Original stills are retained as source references and excluded from the mobile export. Linear filtering, antialiasing and smooth SVG control plates replace the old primitive presentation.

Player-facing chains read Strike/Burst rather than L/H. Internal recipe grammar remains unchanged. Basic attacks cost 7 stamina or 6 Mage mana; heavy attacks cost 18 stamina or 13 Mage mana. Resource recovery pauses for 0.85s after attacks/casts/dodges, then stamina recovers at 18/s. Basic cooldowns are 0.26s Warrior / 0.32s ranged / 0.48s heavy. Local practice and local movement prediction update at 60Hz; online simulation remains authoritative at 30Hz.

Enemy windups: husk 0.30s, skulk 0.22s, elite 0.48s; chain gap 0.22s; recovery cadence 1.45s normal / 1.85s elite. Moth shots travel at 350 units/s after a 0.36s windup; the boss ring retains 1.05s readable warning. New online adventures receive 60 starting gold. Offline training receives 200 gold, a training-court shortcut and merchant access; purchases explain insufficient gold, sold-out stock and sanctuary restrictions.

Protocol 2 requires the updated client because obstacle geometry and resource rules changed. No rewards can be transferred from training to online play. The new painted launch artwork has a native, skippable 1.8s title animation (1.1s with reduced motion). Android CI builds the APK; no iOS IPA/signing or physical-phone validation is claimed. Voice chat remains outstanding.

## Account and party entry refresh · 2026-11-28

The normal user flow is sign in/create account/play as guest, then open the party lobby. Friends are shown directly, with search, request handling and an Invite action; received dungeon invitations offer Join/Decline. Existing expeditions can be resumed from the same lobby. Private adventure IDs remain internal identifiers in invitation payloads, not a required code-entry step. The server's existing friendship, sanctuary, original-membership and capacity checks still decide whether an invite or join is allowed. This is a client-flow update and does not itself establish a new backend deployment.
