# Combat system

Manual twin-stick combat: movement is independent of aiming. A right-stick drag repeatedly performs a basic attack in the chosen direction. A short stationary right-stick tap submits L; Heavy/Focus submits H. Discrete commands advance combos. Holding attack does not automatically complete a combo. L costs 4 resource, H 8, and finishers cost 6 or 12 more. Mages use mana; fighters/archers use stamina. Finite resources and recovery prevent unlimited finishers.

Each starting class has 12 authored patterns, unlocked at levels 1,2,3,4,5,6,7,8,10,12,14,16. Patterns include LLL, LLH, LHL, HLL, LHH, HLH, HHL, HHH and four-step extensions. Continue within 0.85 seconds; early input has a 0.18-second buffer. Recipes support burst damage, root, slow, stun, push/pull, exposed targets, burning damage, dash, shields and healing. Bosses resist root/stun duration and ignore displacement. See balance.json for exact recipes.

Attacks use zones or swept projectile collision. Enemy chains mark multiple future strike locations; committed melee marks remain dangerous after the initial swing. Moth volleys wind up before release and are canceled if the source is dead or stunned at release. Dodging grants 0.22 seconds of invulnerability for 24 stamina with a 0.65-second cooldown. Basic heavy attacks and the discrete H combo input are separate paths.

Four manually equipped active skills coexist with always-on learned passives. Damage, range, arrow counts, protection and support improve with rank. Weapon/charm attack and armor protection apply to authoritative combat. Armor protection caps at 30%. Rest clears full fatigue in approximately 15 seconds; movement, attacks and damage interrupt rest. Resurrection requires a nearby ally, a Soul Thread, three uninterrupted seconds and a living rescuer.

Combos currently unlock through adventure levels. Boss-scroll drops, per-skill specialization forks, player-authored combos, cross-Way combo synthesis and advanced cancel rules remain future work.
