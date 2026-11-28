# Jobs and skills

Three playable starting jobs; all nine Ways are available for hybrid learning. Other starting classes remain unreleased. Natural Way cost is 2+current rank; related 3+rank; cross-Way 4+rank. Rank cap is 3. Learning/equipping requires sanctuary. Four active slots; learned passives always apply.

| Skill | Way | Type | Effect |
|---|---|---|---|
| Crescent Oath | Warrior | active | A broad cutting arc; upgrades widen reach. |
| Splinter Choir | Archer | active | A fan of piercing arrows; upgrades add arrows. |
| Cinder Psalm | Mage | active | An explosive cinder; upgrades increase blast radius. |
| Borrowed Dawn | Guardian | active | Shield nearby allies for six seconds. |
| Blood Toll | Berserker | active | A powerful close shockwave; costs stamina. |
| Resonance | Battlemage | active | A circular interrupt around the caster. |
| Ghost Step | Assassin | active | Invulnerable dash toward your aim. |
| Kindle Life | Cleric | active | Heal actual missing health in a nearby circle. |
| Lantern Familiar | Summoner | active | Bind a pursuing wisp for twelve seconds. |
| Iron Lungs | Warrior | passive | Reduce fatigue accumulation by 18% per rank. |
| Fletched Fate | Archer | passive | Increase basic attack damage by 8% per rank. |
| Still Waters | Mage | passive | Add 1 mana regeneration per second per rank. |
| Living Bastion | Guardian | passive | Reduce incoming damage by 7% per rank. |
| Defiant Heart | Berserker | passive | Deal extra damage below half health. |
| Rune Temper | Battlemage | passive | Increase all attack damage by 6% per rank. |
| Weightless | Assassin | passive | Add 8 movement speed per rank. |
| Second Dawn | Cleric | passive | Increase healing received by 10% per rank. |
| Patient Light | Summoner | passive | Increase familiar damage by 25% per rank. |

## Combo discoveries

| Class | Recipe | Pattern | Level | Effect |
|---|---|---|---:|---|
| Warrior | Oathbreaker | LLL | 1 | damage / burst |
| Warrior | Bell Ringer | LLH | 2 | root / burst |
| Warrior | Crescent Reap | LHL | 3 | knockback / burst |
| Warrior | Breaching Step | HLL | 4 | dash / dash |
| Warrior | Iron Reprisal | LHH | 5 | shield / ward |
| Warrior | Undertow | HLH | 6 | pull / burst |
| Warrior | Sundering Mark | HHL | 7 | exposed / burst |
| Warrior | Worldsplitter | HHH | 8 | stun / burst |
| Warrior | Whirling Oath | LLLL | 10 | damage / burst |
| Warrior | Blood Script | LLLH | 12 | burn / burst |
| Warrior | Choirbreaker | LHLH | 14 | slow / burst |
| Warrior | Second Wind | HLHL | 16 | heal / ward |
| Mage | Cinder Detonation | LLL | 1 | damage / bolt |
| Mage | Frost Bind | LLH | 2 | root / bolt |
| Mage | Tempest Fan | LHL | 3 | knockback / fan |
| Mage | Rift Step | HLL | 4 | dash / dash |
| Mage | Crystal Ward | LHH | 5 | shield / ward |
| Mage | Gravity Verse | HLH | 6 | pull / bolt |
| Mage | Arcane Exposure | HHL | 7 | exposed / bolt |
| Mage | Meteor Verse | HHH | 8 | stun / bolt |
| Mage | Starfall Halo | LLLL | 10 | damage / burst |
| Mage | Searing Script | LLLH | 12 | burn / bolt |
| Mage | Absolute Zero | LHLH | 14 | slow / fan |
| Mage | Soul Siphon | HLHL | 16 | heal / ward |
| Archer | Piercing Draw | LLL | 1 | damage / bolt |
| Archer | Briar Snare | LLH | 2 | root / bolt |
| Archer | Splinter Rain | LHL | 3 | knockback / fan |
| Archer | Wind Step | HLL | 4 | dash / dash |
| Archer | Reedguard | LHH | 5 | shield / ward |
| Archer | Tether Shot | HLH | 6 | pull / bolt |
| Archer | Hunter Mark | HHL | 7 | exposed / bolt |
| Archer | Thunderhead | HHH | 8 | stun / bolt |
| Archer | Arrowstorm | LLLL | 10 | damage / burst |
| Archer | Venom Script | LLLH | 12 | burn / bolt |
| Archer | Winter Volley | LHLH | 14 | slow / fan |
| Archer | Life Thread | HLHL | 16 | heal / ward |

## Mobile refresh 0.3 · 2026-11-28

Android/iOS landscape layout now uses viewport anchors and platform safe insets, including reversed landscape. Player HUD, touch controls and fitted menus were checked at 16:9 phone, notched ultrawide phone and 4:3 tablet dimensions. These are rendered layout tests, not physical device certification.

Gameplay uses cached TileMapLayer paving/inlay/wall layers, a painted 384-unit floor repeat and 128-unit obstacle grid with painted pillar props. Player sprites use 4×4 sheets (four frames each for idle, run, attack and dodge), registered per-frame pivots and AnimatedSprite2D. The five enemy kinds use a 6×5 atlas with idle, moving and attacking frames; attack phase comes from server state. Original stills are retained as source references and excluded from the mobile export. Linear filtering, antialiasing and smooth SVG control plates replace the old primitive presentation.

Player-facing chains read Strike/Burst rather than L/H. Internal recipe grammar remains unchanged. Basic attacks cost 7 stamina or 6 Mage mana; heavy attacks cost 18 stamina or 13 Mage mana. Resource recovery pauses for 0.85s after attacks/casts/dodges, then stamina recovers at 18/s. Basic cooldowns are 0.26s Warrior / 0.32s ranged / 0.48s heavy. Local practice and local movement prediction update at 60Hz; online simulation remains authoritative at 30Hz.

Enemy windups: husk 0.30s, skulk 0.22s, elite 0.48s; chain gap 0.22s; recovery cadence 1.45s normal / 1.85s elite. Moth shots travel at 350 units/s after a 0.36s windup; the boss ring retains 1.05s readable warning. New online adventures receive 60 starting gold. Offline training receives 200 gold, a training-court shortcut and merchant access; purchases explain insufficient gold, sold-out stock and sanctuary restrictions.

Protocol 2 requires the updated client because obstacle geometry and resource rules changed. No rewards can be transferred from training to online play. The new painted launch artwork has a native, skippable 1.8s title animation (1.1s with reduced motion). Android CI builds the APK; no iOS IPA/signing or physical-phone validation is claimed. Voice chat remains outstanding.

## Account and party entry refresh · 2026-11-28

The responsive `HeroSelect` roster shows every one of the nine configured jobs. Warrior, Archer and Mage have enabled selection buttons. Guardian, Berserker, Battlemage, Assassin, Cleric and Summoner are marked Coming soon and cannot be chosen as starting jobs. Their existing Ways/skills remain available through the implemented hybrid progression rules; listing a roster card does not release its starting class.
