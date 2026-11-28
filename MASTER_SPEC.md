# MASTER GAME DESIGN & DEVELOPMENT SPECIFICATION

## 1. Developer instructions

Act as an autonomous senior game development studio consisting of game designers, gameplay programmers, multiplayer engineers, technical artists, UI designers, security engineers and QA testers.

Build an original, production-quality, hardcore 2D top-down multiplayer action dungeon RPG.

Use Godot 4 and GDScript for the game client. Inspect the local development environment before selecting additional technologies.

Maintain the following project documentation:

- GAME_DESIGN.md
- TECHNICAL_ARCHITECTURE.md
- COMBAT_SYSTEM.md
- JOBS_AND_SKILLS.md
- MONSTER_DESIGN.md
- MULTIPLAYER.md
- ART_DIRECTION.md
- ASSET_REGISTRY.md
- SECURITY.md
- DEVELOPMENT_ROADMAP.md
- PROGRESS.md
- AGENTS.md

These documents must remain synchronized with implementation.

Do not silently change established game mechanics. Make reasonable implementation decisions where details are unspecified and document them.

Use image generation capabilities to create original game assets wherever available.

Do not build a generic RPG template. Build a distinctive game with responsive combat, meaningful teamwork, extraordinary power scaling and deep character customization.

## 2. Game identity

Genre: Hardcore cooperative action-survival dungeon RPG.

Perspective: True 2D top-down.

Platforms: Android, iOS and desktop.

Primary audience: Players who enjoy challenging combat, character builds, cooperative gameplay, powerful bosses, exploration and long-term progression.

The game should be lightweight enough to run on modest mobile devices while providing impressive combat effects and satisfying gameplay.

The visual accessibility and social appeal of classic lightweight multiplayer games should coexist with the mechanical depth of hardcore RPGs.

The primary experience is dungeon exploration. Competitive modes complement the main experience.

The game must not become an idle RPG, automatic combat game or generic MMORPG.

## 3. Core gameplay loop

Players create an account and enter the Adventurer's Hub.

They can create a party, join friends, find teammates or begin a solo adventure.

Before entering a new dungeon adventure, each player selects a starting job and prepares their starting equipment and supplies.

Players enter the dungeon at its initial floor.

Inside the dungeon, players:

- Explore rooms.
- Fight monsters.
- Discover secrets.
- Open and destroy appropriate containers.
- Collect loot.
- Gain EXP.
- Level up.
- Earn skill points.
- Unlock active and passive abilities.
- Upgrade existing abilities.
- Acquire weapons and equipment.
- Manage hunger, stamina, mana and fatigue.
- Recover fallen teammates.
- Defeat bosses.
- Ascend to higher floors.

The party becomes increasingly powerful as it progresses.

Dungeon progression can be suspended and resumed across multiple play sessions.

An adventure can last days, weeks or longer.

## 4. Game modes

### Solo Dungeon

A single player explores the dungeon independently.

Enemy encounters and boss mechanics must support solo play.

Solo players must have access to alternative survival and recovery mechanics so that multiplayer is not mandatory.

### Cooperative Dungeon

Supports two to four players.

Players cooperate to survive, explore, defeat bosses and develop complementary builds.

### Dungeon Race

Two or more parties enter separate instances of an equivalent dungeon challenge.

Victory is determined by objective completion, survival and completion time.

### Party Arena

Competitive four-versus-four combat.

Players receive standardized progression budgets and construct builds before combat.

Persistent dungeon equipment and excessive dungeon power must not create unfair competitive advantages.

### Last Stand

Solo players or parties survive increasingly difficult waves of enemies.

### Boss Challenges

Dedicated encounters against powerful bosses with independent rankings and rewards.

Prioritize the cooperative dungeon experience before implementing competitive modes.

## 5. Persistent adventure system

Every dungeon adventure is an independent persistent game instance.

A player may participate in multiple saved adventures simultaneously.

Example:

- Solo adventure: Floor 15.
- Adventure with Party A: Floor 47.
- Adventure with Party B: Floor 8.

Each adventure independently stores:

- Party membership.
- Character jobs.
- Character levels.
- EXP.
- Skill points.
- Learned abilities.
- Ability upgrade levels.
- Equipment.
- Inventory.
- Currency.
- Dungeon seed.
- Current floor.
- Discovered rooms.
- Defeated bosses.
- Quest state.
- Survival attributes.
- Death state.
- Remaining Dungeon Seals.
- Relevant world state.

Items, levels and skills cannot be transferred between independent adventures.

Original party members should normally resume their adventures together.

Provide controlled mechanisms for continuing when a member is unavailable. Absent members must not receive progression rewards.

Do not allow unrestricted strangers to join advanced adventures and receive free progression.

## 6. Dungeon architecture

The dungeon consists of ascending floors.

Floors contain combinations of:

- Ordinary combat rooms.
- Elite encounters.
- Boss chambers.
- Dark rooms.
- Trapped rooms.
- Treasure chambers.
- Hidden passages.
- Puzzle rooms.
- Abandoned camps.
- Resource areas.
- Merchants.
- Sanctuaries.
- Environmental hazards.
- Rare events.
- Secret bosses.

Use a combination of handcrafted room templates and procedural assembly.

Procedural generation must create meaningful encounters rather than randomly scattering enemies.

Different floors and regions should have distinct environmental identities.

Potential environments include ancient ruins, underground forests, volcanic chambers, frozen temples, abandoned civilizations, cursed castles and supernatural dimensions.

Dungeon difficulty must evolve through enemy behaviour, environmental mechanics, encounter composition and power scaling.

Avoid repetitive corridors and identical rooms.

## 7. Combat system

Combat is real-time and skill-based.

Players must manually control movement, aiming, attacks, abilities and dodging.

Core combat mechanics:

- Directional movement.
- Manual aiming.
- Basic attacks.
- Heavy attacks where appropriate.
- Dodging and dashing.
- Blocking and parrying where appropriate.
- Projectile collision.
- Melee hit detection.
- Attack windups.
- Recovery animations.
- Interruptions.
- Knockback.
- Stagger.
- Status effects.
- Area-of-effect abilities.
- Temporary invulnerability during appropriate actions.
- Environmental interactions.
- Friendly support abilities.

Attacks must have readable animations and satisfying impact.

Player positioning, timing and decision-making must matter.

High-level characters should be powerful, but skilled lower-level characters should sometimes overcome stronger enemies.

Do not implement automatic combat.

### Mobile controls

Use landscape orientation.

Left virtual joystick controls movement.

Right-side controls support aiming and basic attacks.

Provide dedicated controls for:

- Dodge or dash.
- Equipped active abilities.
- Interaction.
- Consumables.
- Resting.
- Voice chat.
- Communication pings.

Allow customizable control positioning, sizing and opacity.

### Desktop controls

Support keyboard and mouse.

Provide remappable controls and optional controller support.

## 8. Starting jobs

Players choose one starting job per adventure.

Initial proposed jobs:

### Warrior

Balanced melee fighter.

Strengths: sustained damage, durability and adaptability.

### Guardian

Heavy frontline defender.

Strengths: blocking, protection, enemy aggression management and damage mitigation.

### Berserker

Aggressive melee fighter.

Strengths: high damage, risky combat and power increases under dangerous conditions.

### Archer

Ranged physical attacker.

Strengths: precision, mobility, projectile attacks and ranged pressure.

### Mage

Magical ranged attacker.

Strengths: elemental abilities, area damage and battlefield manipulation.

### Battlemage

Hybrid magical frontline fighter.

Strengths: melee magic, enchantments and close-range abilities.

### Assassin

Mobile burst-damage specialist.

Strengths: evasion, critical attacks, mobility and exploiting enemy weaknesses.

### Cleric

Support and recovery specialist.

Strengths: healing, protection, cleansing, illumination and team survival.

### Summoner

Creature and battlefield control specialist.

Strengths: summons, distractions, coordinated attacks and area control.

Each job has:

- Unique starting attributes.
- A starting weapon or equipment package.
- A starting ability.
- Innate characteristics.
- Skill acquisition affinities.
- Distinct strengths and weaknesses.

Jobs must not permanently restrict a player's build.

No job should be mandatory for completing ordinary dungeon progression.

## 9. The Way system

The Way system is one of the game's defining features.

Jobs determine starting characteristics and skill acquisition costs, not permanent ability restrictions.

Players may invest skill points into any available Way.

Initial Ways correspond to the nine starting jobs.

An Archer can learn Mage abilities.

A Guardian can learn Assassin abilities.

A Cleric can invest in melee combat.

A Mage can specialize in summoning.

Each job receives discounted skill costs in its natural Way and potentially related Ways.

Example skill costs:

- Natural Way: 2 points.
- Related Way: 3 points.
- Unrelated Way: 4 or 5 points.

These values are initial balancing parameters.

Skills may have:

- Prerequisite abilities.
- Minimum character levels.
- Required attribute values.
- Required investments in a Way.
- Multiple upgrade levels.
- Evolution branches.
- Synergies with other abilities.

Support hybrid builds and unconventional character development.

Players must make meaningful choices because skill points are limited.

## 10. Active and passive abilities

Active abilities require player activation.

Passive abilities modify character behaviour, attributes or other abilities.

Active abilities may consume mana, stamina, charges or other resources.

Players can learn multiple active abilities but equip only a limited number simultaneously.

Begin testing with four equipped active abilities.

Passive abilities do not require active equipment slots.

Skills must support:

- Damage.
- Healing.
- Protection.
- Mobility.
- Summoning.
- Crowd control.
- Resource recovery.
- Illumination.
- Exploration.
- Survival.
- Team support.
- Ability modification.

Abilities should evolve beyond numerical upgrades.

Example Mage progression:

Fireball becomes Explosive Fireball, then Inferno, then Meteor Dominion or another specialized evolution.

Higher-level abilities should visibly and mechanically demonstrate extraordinary power.

## 11. Character attributes

Implement an extensible attribute system.

Potential attributes:

- Maximum health.
- Maximum mana.
- Maximum stamina.
- Physical attack.
- Magical attack.
- Physical defence.
- Magical defence.
- Attack speed.
- Movement speed.
- Critical chance.
- Critical damage.
- Ability cooldown modifiers.
- Resource regeneration.
- Fatigue resistance.
- Status resistance.
- Healing effectiveness.
- Threat generation.
- Evasion modifiers.

Attributes must support temporary modifiers, equipment modifiers, passive abilities and environmental effects.

Avoid uncontrolled exponential scaling that makes combat impossible to balance.

## 12. EXP and leveling

Dungeon EXP is primarily shared among participating party members.

EXP sources include:

- Defeating monsters.
- Defeating bosses.
- Discovering significant secrets.
- Opening appropriate treasure containers.
- Completing objectives.
- Surviving major encounters.

Award additional modest EXP for meaningful individual contributions.

Contribution categories include:

- Effective damage.
- Damage mitigation.
- Healing actual missing health.
- Protecting teammates.
- Interrupting enemies.
- Crowd control.
- Reviving allies.
- Exploration.
- Objective completion.

Do not reward last-hit stealing.

Prevent contribution farming through meaningless damage, unnecessary healing or repeated artificial interactions.

Leveling grants skill points and appropriate attribute progression.

## 13. Power scaling

Players must experience dramatic power growth.

Early players struggle against ordinary monsters.

Advanced players can defeat groups of ordinary enemies with powerful abilities.

Endgame players can manipulate large sections of the battlefield.

However, higher-tier enemies should challenge even extremely powerful characters.

Introduce major power tiers as progression milestones.

Proposed tiers:

- Mortal.
- Awakened.
- Ascendant.
- Legendary.
- Mythical.
- Divine.

Power progression should affect:

- Ability range.
- Area of effect.
- Number of projectiles.
- Summon behaviour.
- Mobility.
- Environmental interaction.
- Defensive capabilities.
- Ability combinations.
- Visual effects.

Do not rely exclusively on larger damage numbers.

The desired fantasy is a team of extraordinarily powerful adventurers confronting an entity that operates on an entirely different level of power.

## 14. Monster intelligence

Create a modular monster AI framework.

Ordinary monsters may chase, attack and retreat.

More advanced monsters may:

- Surround players.
- Coordinate attacks.
- Flank targets.
- Dodge visible projectiles.
- Protect vulnerable allies.
- Retreat when appropriate.
- Interrupt healing.
- Attack isolated players.
- React to repeated strategies.
- Use environmental advantages.
- Summon reinforcements.
- Create traps.
- Destroy light sources.
- Apply curses.
- Manipulate terrain.

Enemy intelligence must not rely on unfair input reading or unlimited knowledge of player locations.

Use perception, line of sight, hearing, memory, threat evaluation and tactical behaviour.

Different monster species should behave differently.

Create reusable AI components and encounter-specific behaviour.

## 15. Boss system

Bosses are a central attraction of the game.

Bosses must have distinct identities, animations, attack patterns and mechanics.

Support:

- Multiple combat phases.
- Telegraphed attacks.
- Powerful special abilities.
- Environmental manipulation.
- Summoned enemies.
- Destructible components.
- Vulnerability windows.
- Adaptive behaviour.
- Temporary transformations.
- Player separation.
- Area denial.
- Projectile reflection.
- Magical absorption.
- Gravity manipulation.
- Darkness.
- Spatial distortion.
- Status effects.

Every major attack must have understandable counterplay.

Do not create unavoidable deaths without meaningful warning or response opportunities.

Boss difficulty must arise from mechanics, intelligence, power and execution requirements.

Bosses should feel like encounters against supernatural beings rather than oversized ordinary monsters.

Boss fights should encourage voice communication and teamwork.

## 16. Survival systems

Maintain five principal survival attributes:

- Health.
- Mana.
- Stamina.
- Fatigue.
- Hunger.

### Stamina

Used for immediate physical actions such as sprinting, dodging, blocking and certain attacks.

Naturally regenerates.

### Fatigue

Represents accumulated exhaustion from extended activity.

Fatigue increases through fighting, sprinting, heavy attacks, repeated dodging and demanding abilities.

Higher fatigue reduces recovery efficiency and certain combat capabilities.

Fatigue must not completely prevent players from fighting.

### Catch Your Breath

Replace mandatory sleeping with an active resting mechanic.

When players become significantly fatigued, display a subtle warning.

Players may voluntarily enter a resting stance.

Resting rapidly reduces fatigue over a short period, initially targeting approximately 10–20 seconds.

Players may cancel resting immediately.

Taking damage interrupts resting.

Teammates can protect resting players.

Campfires, sanctuaries, food, potions and support abilities can improve recovery.

Implement fatigue-related passives and abilities.

Examples:

- Second Wind.
- Iron Lungs.
- Meditation.
- Battle Endurance.
- Revitalizing Aura.
- Limit Break.

### Hunger

Hunger decreases gradually during dungeon exploration.

Players acquire food through supplies, exploration, hunting and appropriate monster drops.

Not every monster is edible.

Food restores hunger and may provide temporary buffs.

Cooking should be simple and useful.

Avoid frequent mandatory eating or tedious survival management.

### Camps

Allow players to establish temporary resting areas in appropriate locations.

Camps may provide enhanced recovery and simple cooking.

Camps are not automatically safe from monsters.

## 17. Darkness and illumination

Certain rooms and environments contain genuine darkness.

Players cannot automatically see everything in unexplored dark areas.

Implement dynamic 2D lighting and appropriate visibility mechanics.

Light sources include:

- Torches.
- Lanterns.
- Campfires.
- Magical projectiles.
- Light spells.
- Support auras.
- Equipment enchantments.
- Night vision abilities.

Different light sources have different limitations.

Torches may occupy equipment slots.

Lanterns may require fuel.

Magical illumination may consume mana.

Some monsters are attracted to light.

Others avoid it.

Certain enemies can extinguish light sources or create supernatural darkness.

Darkness should create tactical encounters without making the game inaccessible or visually unreadable.

## 18. Inventory and equipment

Implement adventure-specific inventory.

Item categories include:

- Weapons.
- Armour.
- Accessories.
- Consumables.
- Food.
- Materials.
- Quest items.
- Resurrection items.
- Magical artifacts.
- Survival equipment.

Equipment should support meaningful build customization.

Item rarity alone must not determine usefulness.

Rare equipment can introduce unique mechanics, ability modifications and unusual synergies.

Support stackable items, equipment comparison, item descriptions, quick-use slots and controlled item sharing between party members.

Use server-validated inventory transactions.

## 19. Death and resurrection

When a player dies, their body remains at the location of death.

The dead player can spectate surviving teammates.

Surviving players may recover the fallen teammate using appropriate resurrection items or abilities.

Resurrection requires reaching the fallen player's body.

Resurrection takes time and may be interrupted.

Resurrected players return with partial health and appropriate temporary penalties.

Resurrection items must be scarce enough to preserve tension.

Avoid prolonged periods where dead players have nothing meaningful to do.

Solo adventures require alternative recovery mechanisms.

## 20. Party wipe and Dungeon Seals

Each adventure begins with a limited number of Dungeon Seals.

Initial proposed value: three.

When every party member dies:

- Consume one Dungeon Seal.
- Return the party to its most recent sanctuary.
- Apply appropriate resource and loot penalties.
- Preserve established character levels and learned abilities.

Certain exceptional accomplishments may restore a seal.

When no seals remain and another recovery is unavailable, the adventure permanently ends.

Archive the adventure in each player's account history.

Record its highest floor, character builds, bosses defeated and major accomplishments.

Dungeon Seals cannot be purchased with real money.

All numerical values must remain configurable for playtesting.

## 21. Saving and sanctuaries

Sanctuaries are designated safe locations within the dungeon.

Players can:

- Rest.
- Manage equipment.
- Purchase available supplies.
- Upgrade skills.
- Organize inventory.
- Prepare for future encounters.
- Suspend the adventure.

The server must persist authoritative game state.

Players cannot reload an older save to reverse deaths, duplicate items or repeatedly reroll loot.

Support disconnection recovery and reconnection.

Use transactional persistence and appropriate recovery mechanisms to prevent corruption or duplication.

## 22. Multiplayer architecture

Multiplayer is a foundational requirement, not an afterthought.

Design the game around authoritative server simulation.

Support:

- Account authentication.
- Party creation.
- Party invitations.
- Matchmaking.
- Private adventures.
- Public party discovery.
- Instance management.
- Reconnection.
- Persistent adventure state.
- Regional server support.
- Latency indicators.
- Network synchronization.
- Player movement prediction.
- Interpolation.
- Server reconciliation.

The client sends input and action requests.

The server validates and determines authoritative outcomes.

Clients must not be trusted to determine:

- Damage.
- EXP.
- Character levels.
- Skill points.
- Loot.
- Currency.
- Inventory.
- Ability cooldowns.
- Death.
- Resurrection.
- Boss defeat.
- Dungeon completion.
- Account progression.

Implement the offline or local prototype using compatible simulation boundaries so networking can be introduced without rewriting core gameplay.

## 23. Voice communication

Voice chat is a core feature.

Players should be able to communicate naturally during exploration and combat.

Implement:

- Party voice channels.
- Voice communication in party lobbies.
- Open microphone mode.
- Push-to-talk mode.
- Microphone mute.
- Individual player mute.
- Individual volume adjustment.
- Speaking indicators.
- Connection indicators.
- Noise suppression where supported.
- Appropriate echo cancellation.
- Voice permission handling.
- Reporting and blocking.
- Automatic reconnection where appropriate.

Voice must not significantly interfere with gameplay networking.

Evaluate established voice communication technologies rather than implementing an unreliable audio transport from scratch.

Do not require voice chat for players who prefer text or accessibility alternatives.

## 24. Text chat and pings

Support:

- Party text chat.
- Lobby chat.
- Private messages.
- Guild chat when guilds are implemented.
- Quick communication commands.
- Contextual map and world pings.

Example pings:

- Enemy here.
- Need healing.
- Need help.
- Retreat.
- Regroup.
- Resting.
- Need light.
- Fallen teammate.
- Boss incoming.
- Treasure discovered.

Players should be able to communicate effectively without a microphone.

## 25. Permanent account progression

Account progression exists independently from dungeon progression.

Permanent account data includes:

- Username.
- Profile avatar.
- Adventurer rank.
- Account experience.
- Job mastery.
- Achievements.
- Titles.
- Cosmetics.
- Friends.
- Guild membership.
- Adventure history.
- Boss records.
- Competitive ratings.
- Highest floors reached.
- Relevant statistics.
- Unlocked content.

Dungeon progression must not transfer directly into unrelated adventures.

Permanent progression should provide recognition, customization and additional options rather than overwhelming combat advantages.

## 26. Adventurer ranks

Use achievement-based rank progression.

Proposed ranks:

F, E, D, C, B, A, S, SS and EX.

Rank advancement should require meaningful accomplishments.

Possible requirements include defeating particular bosses, reaching major dungeon milestones and completing special trials.

Do not allow players to obtain elite ranks merely by farming weak enemies repeatedly.

## 27. Job mastery

Players earn permanent mastery by meaningfully playing different jobs.

Mastery may unlock:

- Alternative starting options.
- Cosmetics.
- Titles.
- Special animations.
- Additional build options.
- Job-specific achievements.

Avoid excessive permanent damage or defence bonuses.

Veterans should be able to start adventures with beginners without trivializing early gameplay.

## 28. Achievements and rankings

Support:

- Global highest-floor records.
- Solo records.
- Party records.
- Boss completion times.
- Dungeon race rankings.
- Competitive rankings.
- Job mastery records.
- Secret achievements.
- First-clear recognition.
- Seasonal challenges.

Example titles:

- God Slayer.
- Lone Wolf.
- Immortal.
- Saviour.
- Pioneer.
- Against All Odds.
- Unorthodox.

Achievements must recognize meaningful accomplishments rather than exclusively rewarding playtime.

## 29. Guilds and social systems

Players may create or join permanent guilds.

Guilds may have:

- Names.
- Emblems.
- Member roles.
- Guild chat.
- Guild achievements.
- Boss records.
- Cooperative challenges.
- Rankings.

Guild membership must not be mandatory for progression.

Support friends, invitations, player blocking, reporting and recent teammates.

## 30. Adventurer's Hub

Create a polished central interface outside the dungeon.

Primary navigation:

- Play.
- Saved Adventures.
- Party.
- Profile.
- Jobs.
- Guild.
- Rankings.
- Codex.
- Inventory or account collection.
- Marketplace.
- Settings.

The hub should be lightweight and responsive.

Do not create an expensive open-world MMORPG town for the initial release.

Profiles should clearly display a player's identity, rank, accomplishments, preferred jobs and active adventures.

## 31. Art direction

Create an original minimalist top-down visual identity.

Characters should remain compact and readable at gameplay scale.

Use recognizable silhouettes, equipment, weapons and ability effects to distinguish jobs.

Avoid generic asset-pack aesthetics.

The world should feel atmospheric, dangerous and mysterious.

Ordinary monsters should be visually readable.

Major bosses should be spectacular, intimidating and substantially larger than players when appropriate.

Use strong visual contrast between:

- Characters.
- Enemies.
- Terrain.
- Interactable objects.
- Loot.
- Friendly effects.
- Hostile effects.
- Attack warnings.

Prioritize combat readability over excessive visual decoration.

Use dynamic lighting, particles, impact effects and carefully controlled screen shake.

Provide accessibility options for reduced flashes, reduced screen shake and effect intensity.

## 32. Asset generation pipeline

Use available image generation capabilities to create original assets.

First establish a master visual style guide.

Create reference sheets before generating large asset batches.

Maintain consistent:

- Perspective.
- Character proportions.
- Line weight.
- Colour treatment.
- Lighting.
- Sprite dimensions.
- Animation style.
- Weapon attachment points.
- Visual scale.

Use modular character assets wherever practical.

Separate appropriate components:

- Base body.
- Head.
- Armour.
- Weapon.
- Shield.
- Accessories.
- Ability effects.

Use programmatic rotation and animation where appropriate.

Generate assets for:

- Player characters.
- Monsters.
- Elite monsters.
- Bosses.
- Weapons.
- Armour.
- Equipment icons.
- Consumables.
- Skill icons.
- Dungeon tilesets.
- Doors.
- Chests.
- Traps.
- Environmental props.
- Campfires.
- Torches.
- Magical effects.
- Projectiles.
- Summons.
- UI components.
- Profile cosmetics.

Animation requirements may include:

- Idle.
- Movement.
- Attack.
- Heavy attack.
- Casting.
- Dodge.
- Block.
- Hit reaction.
- Death.
- Resting.
- Special abilities.

Do not assume generated spritesheets are automatically usable.

Inspect frame alignment, consistency, transparency and animation quality.

Normalize dimensions and pivot points.

Build Godot-compatible animation resources.

Maintain an asset registry containing source files, generated assets, frame dimensions, animation names and integration status.

Never claim an asset was generated or integrated unless it actually exists and has been inspected.

## 33. Audio

Design an audio system supporting:

- Combat impacts.
- Weapon sounds.
- Footsteps.
- Monster sounds.
- Boss warnings.
- Environmental ambience.
- Magical effects.
- UI feedback.
- Dungeon music.
- Boss music.
- Voice chat.

Important attack warnings must have both visual and appropriate audio cues.

Provide independent volume controls.

Use original or properly licensed audio.

## 34. Security

The game must be resistant to cheating, but do not claim it is impossible to hack.

Implement:

- Server-authoritative simulation.
- Input validation.
- Rate limiting.
- Authentication.
- Authorization.
- Secure session management.
- Transactional inventory updates.
- Duplicate request protection.
- Replay protection where appropriate.
- Movement validation.
- Ability validation.
- Cooldown validation.
- Server-generated loot.
- Server-controlled random outcomes.
- Suspicious activity logging.
- Administrative moderation.
- Secure database access.
- Protected secrets.
- Audit trails for valuable transactions.

Never embed server secrets or privileged credentials in the client.

Do not trust client-side values simply because they were transmitted over an authenticated connection.

Use appropriate testing against item duplication, unauthorized progression and manipulated combat requests.

## 35. Monetization

Do not introduce pay-to-win systems.

Acceptable monetization may include:

- Character cosmetics.
- Weapon appearances.
- Profile customization.
- Emotes.
- Visual effects.
- Optional cosmetic passes.
- Noncompetitive cosmetic supporter rewards.

Do not sell combat advantages, Dungeon Seals, guaranteed boss victories or exclusive superior resurrection mechanics.

## 36. Performance requirements

Design for modest mobile devices.

Prioritize:

- Stable frame rates.
- Efficient sprite atlases.
- Object pooling.
- Limited unnecessary allocations.
- Efficient collision detection.
- Appropriate AI update frequencies.
- Network bandwidth efficiency.
- Configurable particle limits.
- Scalable lighting quality.
- Memory management.
- Fast loading.
- Responsive controls.

Test combat with multiple players, summons, monsters and overlapping abilities.

Do not sacrifice combat responsiveness for decorative graphics.

## 37. Initial development milestone

Build a vertical slice before attempting the entire game.

The vertical slice must include:

- One complete original dungeon environment.
- Responsive player movement.
- Manual aiming.
- Basic melee and ranged combat.
- Dodging.
- At least three playable starting jobs.
- An extensible job system supporting all nine jobs.
- An extensible Way and skill system.
- Active and passive skills.
- EXP and leveling.
- Three distinct ordinary monster types.
- One elite monster.
- One impressive multi-phase boss.
- Multiple connected dungeon rooms.
- Basic loot and equipment.
- Health, mana and stamina.
- Fatigue and Catch Your Breath.
- Basic hunger.
- One dark room with functional lighting.
- One sanctuary.
- Basic adventure persistence.
- Functional mobile and desktop controls.
- A polished combat HUD.
- Original generated assets where available.

The vertical slice must be genuinely playable.

A beautiful menu without functional combat does not satisfy the milestone.

## 38. Development execution

Inspect the local workspace and installed software.

Do not overwrite unrelated projects.

Initialize a new project if necessary.

Create the documentation and establish the architecture.

Then begin actual implementation.

Work in dependency order.

Test each major subsystem before expanding it.

Use automated tests where appropriate and manually inspect gameplay and visual quality.

Maintain a record of completed work, incomplete features, technical debt and known defects.

Use configurable data resources for balancing jobs, skills, monsters, bosses, items and progression.

Do not hardcode every gameplay mechanic into individual scene scripts.

Avoid unnecessary architectural complexity, but preserve clear boundaries between simulation, presentation, networking and persistence.

Do not stop after generating a development plan.

Create the project, implement the first milestone and launch the game for testing whenever the environment permits.

If required capabilities or software are unavailable, report the exact blocker and continue with independent work that remains possible.

The project is not complete until its systems are implemented, integrated and tested.

Begin development now.
