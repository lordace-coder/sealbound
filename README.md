# Sealbound · The Hollow Choir

Playable alpha of an original top-down cooperative dungeon RPG. Godot 4 client; authoritative Go module in the existing Zodiac backend. Android controls are the primary layout. This is a vertical slice, not the full production game described in the master specification.

Open `project.godot` with Godot 4.7.2, or run `Launch.ps1`. A Windows executable is in the adjacent Build folder when exported. Choose Practice for a local test, or Play Online for shared Zodiac sign-in. Online requires the Sealbound server module to be deployed; a healthy Zodiac `/healthz` alone does not confirm that deployment.

Two players are supported; parties can contain one to four. Use Sign in, Create account or Play as guest, then open the party lobby. Create a new expedition, resume an existing one, or invite a friend directly while at the sanctuary. Received invites have Join/Decline actions. Returning members keep their original build. Sign-in has no server-domain or adventure-code fields.

Left analog moves. Drag right analog to aim and attack; release to stop. Tap Strike and Burst to compose unlocked touch combos, or tap the right analog for Strike. Dodge and the four equipped abilities have separate buttons. Open Combos for recipes. Desktop: WASD, mouse aim, LMB attack, Space dodge, E interact, 1–4 skills, Q tonic, F ration, R rest, Tab Ways, I bag. Menus do not pause an online world.

The eastern gate advances only after every wave is cleared. The minimap shows party members and enemies. Armor, weapons and charms can be compared and equipped at the sanctuary. Bag, vault and merchant stock belong to this adventure. Four total wipes exhaust three recoveries and archive the run.

## Build and validation

Windows: `godot --headless --path . --export-release "Windows Desktop" ../Build/Sealbound.exe` with matching templates installed.

Android: use the hosted **Sealbound Android build** action in the Sealbound repository. It follows the existing Zodiac action and installs the Android toolchain on GitHub. See ANDROID_BUILD.md for artifacts and optional signing secrets. No local Android SDK/JDK is required for this route. Local export uses Java 17 and Android 36/build tools 36.1.0, matching the existing Zodiac Godot 4.7.2 setup. Physical device verification remains outstanding.


Tests: `godot --headless --path . --script tests/simulation_test.gd`, then `tests/touch_test.gd` and `tests/expansion_test.gd`. Rendering tests `tests/visual_test.gd` and `tests/menu_test.gd` require a graphics display. Backend tests are documented in MULTIPLAYER.md.

Mobile update 0.3 adds painted cached tiles, animated actor sheets, safe-area layout, faster enemy chains, visible attack resource costs and a working training wallet. Open Train to fight or Merchant to buy supplies. The new Android build is available through the repository Actions tab after CI completes.

The account/party refresh reuses your signed-in identity in memory, adds direct friends search and invitations, and shows all nine jobs in a clipped responsive roster. Three starting jobs are playable; six say Coming soon. Combat VFX changes are visual only. Physical-device testing and voice chat remain outstanding.
