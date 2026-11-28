# Security

The online server owns all damage, rewards, levels, equipment, prices, stock and inventory mutations. Clients send intent, not outcomes. Inputs reject nonfinite vectors, oversized movement, stale sequence numbers and unauthorized players. Socket hello timeout, read-size limit, input rate limit and chat throttling constrain traffic. TLS is required except explicit development loopback. Auth tokens stay in memory; guest device secrets stay in the platform user-data folder and are never printed in logs.

Existing Zodiac account authentication/session expiry is reused. Logout revokes matching live sockets and sessions are rechecked periodically. Existing friend request authorization and exact friend-code lookup are reused. Invite SQL checks accepted friendship and sender's adventure membership. No public account/email enumeration is added by the new friends endpoint.

Inventory actions execute under the room lock, require sanctuary, validate ownership, cap quantity/capacity and stock, and deduct server prices. Equipped gear cannot be sold by bag-ID reuse. Item transfer removes the source before its next successful use; duplicate deposit/withdraw is rejected. Critical mutation is persisted before success acknowledgment. Save lease ownership and revision checks reject stale instances. Database errors stop affected instances instead of continuing a rollbackable world.

Offline practice saves are editable local files, not trusted online progression. They never import into online adventures. Adventure vaults cannot transfer rewards between runs. Production load testing, abuse moderation/block lists, snapshot schema upgrades, mobile secure credential storage and account recovery UX remain required. This is an alpha and is not a security certification.
