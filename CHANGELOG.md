# Changelog

## 1.0.41
- Protection Warrior: new presets from WoWSims Forever's gear sets (Dec 30, 2026): "WoWSims · Pre-BiS Offensive / Balanced" (pre-raid) and "WoWSims · BiS Offensive / Balanced" (BiS phase), in the web guide and the addon. The Balanced BiS set brings its Wild Leather Armor Kits (chest, legs, feet).
  - Left out, because Protection Warrior wears plate only or because it is PvP rank gear: Spaulders of Containment (mail), Thaloruun, Crown of the Wild King and Destructive Bindings (leather), Premier High Warlord's Shield Wall (PvP rank). Those slots keep the WoW Forever BiS List pick.
  - Added items: Breastplate of Glory (Valdrus Blackthorne, Hyjal Summit) and Girdle of Extracted Answers (The Questioner, Alcaz Prison). Items these sets add to a slot only show when a WoWSims preset puts them on; the optimizer presets don't change.

## 1.0.40
- Fix: the optimizers could put the same weapon in both hands (for example Deathbringer twice in the addon's "Optimize current" tab, where each item you own counts once). A weapon now goes in one hand only, like rings and trinkets.
- Protection Warrior: Prism of Duality is out (a caster trinket). Without it, gear alone can't reach both 8% hit and 5% expertise at 440 Defense, so BiS Balanced now uses the Natural Accuracy flask: 440 Defense, 8.4% hit with the flask, 5.6% expertise. WoWSims: 1759 TPS, 263 damage taken per second, 11184 HP, TMI 0.86%.
  - Tanks use a hit or expertise flask only when gear alone misses a cap; otherwise they keep the caps from gear (Offensive and Balanced 400: Aggression).

## 1.0.39
- Addon, "Optimize current" tab (your own gear): in the BiS phase it now counts the raid flasks too. For DPS it picks the best of no cap flask / Accuracy / Precision like the presets; for every spec the summary shows the flask for the best set and for what you wear, and its hit counts toward the cap.
- That tab's cached result now also depends on the phase (pre-raid / BiS).

## 1.0.38
- Raid flasks: the BiS phase now counts WoW Forever's Natural flasks (raid zones only): +30 Stamina plus 2% hit (Accuracy), crit (Aggression), expertise (Precision) or haste (Swiftness). The sheet shows which one fits the set.
  - Melee DPS BiS: the optimizer tries the set without a cap flask, with Accuracy (hit cap 6% from gear) and with Precision (expertise cap 3% from gear), and keeps the best. Fury and Arms now use Precision; Assassination and Subtlety too; Combat, Retribution, Enhancement, Feral and hunters keep their gear caps and use Aggression.
  - WoWSims, Arms: 1099.8 DPS (new set + Precision) vs 1095.3 (old set + Aggression).
  - Tanks keep reaching the caps with gear and use Aggression (Protection Paladin: Swiftness by its weights). In WoWSims the Protection Warrior Balanced set built around the hit flask had +825 HP and a lower TMI (0.83% vs 1.01%), but 4% less threat (1742 vs 1811 TPS) and 3% more damage taken (268 vs 260 per second).

## 1.0.37
- Tank sheets (Protection Warrior, Protection Paladin, Feral Tank): the crit line now shows the character's total crit (agility + gear + set bonuses), not only the crit printed on the gear. Protection Warrior BiS Balanced: 6.7% total crit. The optimizers already valued agility's crit; only the sheet changed.

## 1.0.36
- Protection Warrior wears plate only: leather, mail and cloth armor is gone from its item lists (checked against the WoWSims item database). Removed: Mask of the Unforgiven, Truestrike Shoulders, Scarletfang Vest, Nightwarden Bindings, Talons of the Iron Raven, Assassin's Waistguard and the leather/cloth resistance pieces.
  - Pre-BiS Budget now reaches 6.4% hit at 440 Defense (it needed the leather Mask of the Unforgiven for 8%).
- Protection Warrior BiS Balanced (440 Def) now uses Handguards of Glory (5 Glory pieces) instead of Chillhowl's Dominion: with plate only it is the one that keeps every cap. 440 Defense, 8.1% hit, 6.1% expertise. WoWSims: 1788 TPS and 260 damage taken per second (Chillhowl: 1771 TPS, 269, and only 4.5% expertise).
- Protection Warrior BiS Offensive keeps Chillhowl's Dominion: 1980 TPS against 1930 with Handguards of Glory. 395 Defense, 8.1% hit, 6.9% expertise.
- New preset for Protection Warrior: BiS Balanced 400 Def (no Anticipation). At least 400 Defense from gear and enchants alone, without Protection Defense talents, plus 8% hit and 5% expertise. Result: 401 Defense without talents, 8.1% hit, 5.6% expertise, with Chillhowl's Dominion and Amalgamation Splitter. WoWSims: 1836 TPS (1773 with Handguards of Glory), 284 damage taken per second.

## 1.0.35
- New spec: Arms Warrior (two-hander), in the web guide and the addon (`/difu spec arms`).
  - Pre-BiS and Raid P1 lists from WoW Forever BiS List (Alliance and Horde), its Arms stat weights (hit 50.3 EP per 1% up to 8%) and the WFB Arms build (Cruelty 5).
  - BiS uses WoWSims Forever's "BiS - Arms" weights, its simmed BiS set as the "WoWSims · BiS" preset, and Battlegear of Glory bonuses. The BiS preset reaches 8% hit and 5% expertise (9.1% / 5.1%). WoWSims: 1081 DPS.
  - The WoWSims link opens the Arms sim with WFB's Arms settings (talents, rotation).
  - WoWSims' BiS main hand is a PvP rank weapon (Premier High Warlord's Greatsword); the preset uses Temerabor, Greatsword of Reckoning instead.
- Protection Warrior BiS Balanced now uses Amalgamation Splitter as main hand (with Prism of Duality as second trinket to keep the caps): 441 Defense, 8.0% hit, 5.6% expertise. WoWSims: 1825 TPS (was 1785), damage taken 265 per second (was 273). Its Split proc deals 3x damage from the front, where a tank stands; WoWSims doesn't triple it, so the real gain is about +5% threat. Offensive keeps Yjn'raathma.

## 1.0.34
- Protection Warrior BiS (Offensive and Balanced) always wear Chillhowl's Dominion (+2% threat) and Battleplate of Glory on head, shoulders, chest and feet (4-piece bonus); the optimizer fills the other slots around them.
  - Balanced: 441 Defense, 8.1% hit, 5.6% expertise. WoWSims: 1785 TPS (+1%), 10239 health (-150), same damage taken.
  - Offensive: 395 Defense, 8.2% hit, 5.5% expertise, 5 Glory pieces (legs too). WoWSims: 1913 TPS (-4% vs 2000), but damage taken 292 per second (-6%) and TMI 1.43% (was 2.06%).

## 1.0.33
- Tank BiS (Protection Warrior, Protection Paladin, Feral Tank): Wild Leather Armor Kit (+4 Defense, +10 Stamina) is now an enchant choice on chest, legs, hands and feet. The BiS presets pick, slot by slot, the kit or the usual enchant; the slot shows the chosen enchant and the WoWSims link exports it.
  - Protection Warrior Balanced now reaches every cap: 443 Defense, 8.1% hit, 5.4% expertise (before: 7.8% hit). Kits on all 4 slots.
  - Protection Paladin Balanced: 441 Defense, 8.3% hit, 5.1% expertise. Feral Tank Balanced: 440 Defense, 8.1% hit, 5.1% expertise. Both with kits on all 4 slots.
  - Offensive presets take kits only where the usual enchant had no threat value (Protection Warrior: legs, hands, feet).
- Chillhowl's Dominion (The Barrow Deeps, first boss): +2% threat, added for Protection Warrior and Protection Paladin. 1% threat = 30 threat EP, measured in WoWSims (Prot Warrior BiS Offensive: 2006 TPS; +200 AP = +133 TPS). The Offensive presets of both now use it.
- Saved presets keep their armor kit choices.

## 1.0.32
- BiS now uses WoWSims Forever's data (Fury, Rogues, Retribution):
  - its BiS stat weights (EP) for the raid phase;
  - its own simmed raid BiS sets, as a new reference preset "WoWSims · BiS";
  - the BiS preset keeps WoWSims' set and changes only the slots needed for the caps (8% hit, 5% expertise). Retribution and Combat already reach both caps, so their BiS is WoWSims' set as is.
  - Fury: Deathbringer and Heart of Wyrmthalak are valued from WoWSims sims (their procs were undervalued). Fury BiS with the caps sims 1070 DPS against 1082 for WoWSims' set, which sits at 4.3% expertise.
- Expertise counts only up to the 5% cap: an item goes over the cap only when its other stats are worth it.
- Raid tier set bonuses for Fury (Battlegear of Glory), Retribution (Justice Battlegear) and Feral DPS (Grovekeeper Ferocity): 2 pieces = 1% attack speed, 4 pieces = +24 Attack Power.
- Up to 6 items per slot in BiS (WoWSims' item and the cap helpers fit next to the list's own picks).
- Addon speed: changing items no longer runs the optimizer (it was recalculated for the stats sheet on every change; about 3 s for tanks). Presets are 10-20 times faster (Protection Warrior Balanced: 3 s -> 0.16 s).

## 1.0.31
- BiS caps for melee DPS and tanks (Fury, Retribution, Feral DPS, Rogues, Enhancement, Protection Warrior, Protection Paladin, Feral Tank): the BiS presets now reach 8% hit AND 5% expertise (no dodges or parries against you), then maximize EP. The Gear tab shows a 5% expertise bar in BiS for all of them.
  - BiS Offensive (tanks): 8% hit + 5% expertise, then threat.
  - BiS Balanced (tanks): 440 Defense + 8% hit + 5% expertise, then tank EP. Protection Warrior tops out at 7.8% hit with 440 Defense (the most Phase 1 items allow); Protection Paladin and Feral Tank reach every cap.
  - WoWSims check: the new sets sim the same as WoW Forever BiS List's Raid P1 lists (within 0.1%) for Retribution, Combat, Assassination and Enhancement.
- BiS slots for those specs can offer a 5th option: a hit/expertise item from another melee list of WoW Forever BiS List when the optimizer needs it for the caps.
- Faster optimizer (web and addon): presets with Defense + hit + expertise now take well under a second.

## 1.0.30
- Raid P1 is here (Barrow Deeps, Hyjal Summit, Onyxia's Lair). The Gear tab (web and addon) has a Pre-BiS / BiS (raid) switch; each phase keeps its own picks.
  - BiS slots offer the top 4 items per slot from WoW Forever BiS List's Raid P1 lists (Alliance and Horde).
  - The route adds the raid steps: Onyxia attunement (Drakefire Amulet), The Barrow Deeps, Hyjal Summit, Onyxia's Lair, The Watchers reputation, and items whose boss is not confirmed yet.
  - The tracked set in BiS is each spec's Tier 1 set (bonus stats count, e.g. Battleplate of Glory 2 pieces = +7 Defense).
- Presets reduced to the reference lists plus:
  - Pre-BiS: Optimal and Budget (no crafts or AH).
  - BiS, DPS and healers: one BiS preset, the set that sims best in WoWSims with the current items. For most specs that is WoW Forever BiS List's Raid P1 list; for Fury it is our caps + EP set (+1.1% DPS).
  - BiS, tanks: BiS Offensive (hit cap, then threat; 440 Defense not required) and BiS Balanced (440 Defense + hit, then tank EP).
  - Removed: Tank stamina, Damage, Max Nature and Max Fire.
- WoWSims link: now sends WoW Forever BiS List's full settings for the spec (talents, rotation, buffs) with your gear, so the sim matches the spec.
- Rogues: hit past the 8% special-attack cap now keeps its value up to the white-hit cap (WoWSims: Combat's Raid P1 list at 16.6% hit sims 2.9% higher than an 8% set).

## 1.0.29
- Fix: Enchant Necklace - Deflection gives +2 Defense on WoW Forever, not the +5 its tooltip shows (confirmed in game: removing an enchanted Horn of Ve'han drops Defense by 7). Tank sets were 3 Defense short of what the plan showed.
- Protection Warrior, Protection Paladin and Feral Tank presets are recalculated with the real value. Optimal, Tank stamina and No crafts/AH still reach 440 Defense; some pieces changed (e.g. Alliance Optimal now uses Sentinel's Waistguard).
- Resistance presets recalculated so they really reach 440 Defense: Max Fire 141, Max Nature 98 (Alliance) / 95 (Horde).
- Feral Tank: the highest pre-raid Defense is now 434.

## 1.0.28
- Protection Warrior: the head and legs enchant is now Arcanum of Protection (+1% dodge), the same as Protection Paladin. It was Lesser Arcanum of Voracity (+8 Stamina).
- Resistance presets (web and addon) now use resistance enchants and count them in the totals and in the WoWSims link:
  - Max Fire: Lesser Arcanum of Resilience (+20 Fire) on head and legs, and Greater Fire Resistance (+15) on the cloak. Fire resistance goes from 98 to 153.
  - Max Nature: Savage Guard (+10 Nature) on the head, and Greater Nature Resistance (+15) on the cloak.
  - Picking any other preset restores the normal enchants.

## 1.0.27
- Addon: the window portrait (top-left corner) shows the icon of the class you are planning instead of always the Warrior icon.
- Addon: the spec icon in the header is now a square icon with a thin gold edge, like the item slots, instead of a round minimap border.
- "No crafts or AH" presets (web and addon) no longer pick Bind on Equip items. Bind types now come from the classic item database: 35 items that WFB lists as dungeon drops are BoE and were being picked, e.g. Alcor's Sunrazor, Flurry Axe, Teebu's Blazing Longsword, Krol Blade and Doomforged Straightedge, plus several T0 gloves/bracers.
  - Engineering-crafted items (`craft_eng`) are excluded as well.
  - The addon now uses the same rule as the web guide (it was ignoring BoE before).

## 1.0.26
- Addon: more compact Gear tab. The weapons (main hand, off hand, ranged) are now visible without scrolling.
  - The window is 1000×720 (was 900×780).
  - Caps sit in a 2×2 grid with thin bars. Long notes moved to the tooltip; short ones stay inline in grey.
  - Avoidance, Survival and Threat tables are laid out in two columns with Now / Plan in each section header.
  - The model description moved to the (i) tooltip next to the sheet title.
  - The next-step box now only shows on the Route tab, so Gear and Optimize use that space.
  - Same layout for every class and spec.

## 1.0.25
- **Every class is now covered: Druid, Hunter, Priest, Rogue and Shaman** join Warrior, Warlock, Mage and Paladin, on the web guide and in the addon (16 new specs):
  - Druid: Balance, Feral DPS, Feral Tank, Restoration · Hunter: Beast Mastery, Marksmanship, Survival · Priest: Discipline, Holy, Shadow · Rogue: Assassination, Combat, Subtlety · Shaman: Elemental, Enhancement, Restoration.
  - Gear lists come from WoW Forever BiS List (top pick + 4 alternatives per slot, Alliance and Horde) with their routes, including each class's T0 / T0.5 chain (Wildheart / Feralheart, Beaststalker / Beastmaster, Devout / Virtuous, Shadowcraft / Darkmantle, The Elements / The Five Thunders).
  - Each spec uses the WFB stat weights. The value of hit up to the cap, of each weapon and of the T0.5 set bonuses comes from the WFB per-item EP, so the Optimal preset reproduces the WFB lists or beats them in EP while reaching the caps first.
  - Caps: 8% physical hit (Rogues keep gaining white hit up to 27% with two weapons), 17% spell hit, 440 Defense for Feral Tank (the pre-raid pool reaches 437). Healers have no hit cap.
  - The plan assumes the WFB build talents; they are listed on the stats panel.
  - The WoWSims button opens each spec's simulator. Restoration Druid and Restoration Shaman have no WoWSims page, so it opens the WoWSims home.
- T0.5 legs come in the "Boots, Legs, and Shoulders" box, so they are no longer marked as unconfirmed.

## 1.0.24
- Addon: the class button is now a dropdown, like on the web guide. It shows the class you are planning (icon + name) and opens a list of every supported class (Warrior, Warlock, Mage, Paladin) in its class color, marking your own class and the current one. Picking a class opens its last used spec.

## 1.0.23
- **New class: Paladin (Holy, Protection, Retribution)**, on the web guide and in the addon. Gear lists come from WoW Forever BiS List (top pick + 4 alternatives per slot, Alliance and Horde) with their routes: Soulforge Armor (T0.5) through the Lightforge chain, the Paladin Royal Seal quest (The Light and How To Swing It), world rare elites and the new Forever quests.
  - Protection: 440 Defense + 8% hit (5% from gear + Precision 3), then the most EP with WFB Paladin tank weights. Build talents: Anticipation 3, Deflection 5, Toughness 2, Precision 3. Deathbone Guardian's +3 Defense counts for the cap.
  - Retribution: 8% hit (5% from gear + Precision 3), then the most EP. It counts the 6-piece Soulforge bonus and reproduces the WFB list exactly.
  - Holy: no hit cap; the most healing EP (healing, Intellect, MP5, crit).
  - The WoWSims button opens the Paladin simulators (Holy is a gear planner there, without a simulation).
- Addon: the stats sheet now also shows for Mage specs (it was missing).

## 1.0.22
- Presets no longer change with your current talents. The plan (presets, Plan column, caps and EP) always assumes the build talents: Anticipation 5/5, Deflection 5/5 and Shield Specialization 5/5 (Protection), Cruelty 5/5 (Fury), Suppression / Devastation (Warlock) and Precision 3/3 (Mage). The Optimize tab still uses the talents you have, because it works with your current gear.
- The talents line on the stats sheet shows each build talent with your rank: green when you have it, red when it is missing, plus a note that the Plan assumes you have it. On the web guide, the talent selectors you are short on turn red.

## 1.0.21
- **Protection: new "Damage: 8% hit + 440 Def (max threat)" preset.** It still reaches 440 Defense and 8% hit first, then picks the gear with the most damage and threat (strength, AP, crit, expertise, weapon DPS and trinket effects) instead of the most stamina. In WoWSims it gives +1.8% threat (Alliance) and +2.5% threat (Horde) over the Optimal preset. It gives up some stamina, and on Horde about 3% more damage taken. Optimal stays the default tank set.
- Trinket effects are now valued with WoWSims simulations (damage or threat gained against an empty slot) instead of estimates:
  - Fury: Hand of Justice is worth less than estimated, and Heart of Wyrmthalak now counts its proc. The Fury Optimal preset now uses Counterattack Lodestone instead of Hand of Justice (+0.5% DPS in WoWSims).
  - Protection threat values for the Damage preset: Adaptive Combat Assistant, Royal Seal of Eldre'Thalas, Hand of Justice and Vigilance Charm.

## 1.0.20
Republish of 1.0.18 and 1.0.19 (the v1.0.19 tag pointed to a commit without the new files, so it never reached CurseForge):
- Protection enchants: the Wild Leather Armor Kit has no known source in Forever yet, so chest, hands, legs and feet use Enchant Chest - Greater Stats, Rugged Armor Kit, Lesser Arcanum of Voracity and Enchant Boots - Greater Stamina. The optimized presets still reach 440 Defense + 8% hit; the Nature and Fire resistance presets were re-found for 440 Defense (one set per faction).
- Enchant check: a check only when your equipped piece has the guide's enchant; "(other)" in orange for a different enchant, "(missing)" in red for none. Same in the Optimize tab.

## 1.0.19
- Protection enchants: the **Wild Leather Armor Kit** (+4 Defense, +10 Stamina) has no known source in Forever yet (its pattern has no vendor, drop or quest in the game data), so chest, hands, legs and feet now use enchants you can get now: Enchant Chest - Greater Stats, Rugged Armor Kit, Lesser Arcanum of Voracity and Enchant Boots - Greater Stamina.
- Without the kits' 16 Defense, the optimized presets still reach 440 Defense + 8% hit with more Defense from gear: Optimal 733 EP (Alliance, 4 Heroism pieces) and 729 EP (Horde, 2 pieces).
- Nature and Fire resistance presets re-found for 440 Defense (one set per faction): Nature 83 (Alliance) / 73 (Horde), Fire 98.

## 1.0.18
- Enchant check: it now compares the enchant on your equipped piece with the one the guide recommends. Check only when it is that enchant; "(other)" in orange when the piece has a different enchant (the tooltip names both), "(missing)" in red when it has none. Same in the Optimize tab, which also shows the guide's enchant next to yours.

## 1.0.17
- **Mage**: new Arcane, Fire and Frost routes, in the addon and on the web guide. The class button now cycles Warrior > Warlock > Mage, so any character can plan any of the three classes.
- Mage model: 17% spell hit cap against level 63 bosses; Precision (read from your talents, 3/3 = 6%) counts towards it. Spell power plus the spec's school damage (Arcane, Fire or Frost), spell crit with the talent crit the WoW Forever BiS List builds use (Arcane: Arcane Instability + Arcane Impact, Fire: Critical Mass), Arcane Mind for Arcane, and EP with the WoW Forever BiS List weights of each spec.
- Sorcerer's Regalia (Mage T0.5) set bonuses count in the stats and the optimizer (3 pieces: +8 MP5, 6 pieces: +23 spell power). Mage route: Sorcerer's / Magister's (T0.5 / T0) steps, The Arcanist's Cookbook, Destroy Morphaz, Water of Hyjal and other new steps. The WoWSims link opens the Mage sim.
- Warlock: hit is now valued with WoW Forever BiS List's own hit weights (Affliction 6.94, Demonology 10.81, Destruction 11.59 EP per 1%) instead of our estimate.

## 1.0.16
- Gear tab: one check per slot (on the icon, when you own the item). The enchant line gets its own check only when that item is equipped and enchanted, or "(missing)" when it is equipped without one; the small red enchant icon only shows when the piece you have equipped in that slot has no enchant.
- Optimize tab: new enchant column. It shows the enchant each item has (green check), with the guide's enchant in grey when yours is a different one, or "NO ENCHANT" plus the enchant the guide recommends.

## 1.0.15
- Protection: the optimizer and the stats now count the **Battlegear of Heroism** set bonuses (4 pieces: proc heal + 10 rage, est. 4.7 EP; 6 pieces: +20 Strength). The Optimal preset now picks 7 Heroism pieces (Alliance) or 6 (Horde) and still reaches 440 Defense + 8% hit: +26 to +34 Strength and +52 to +68 attack power (more threat), more avoidance, about the same Stamina.

## 1.0.14
- Gear tab: every slot shows the enchant it should carry, as on the web guide: a small enchant icon on the slot, the enchant name in the slot label (wide window) and in the tooltip. The icon turns red when the piece you have equipped in that slot has no enchant, and the tooltip says so.
- Wider window (900 px) so every slot shows its item, EP and enchant next to the stats sheet. Use `/difu scale` if it is too big for your screen.

## 1.0.13
- Any character can now plan any supported class: a **Warlock >** / **Warrior >** button next to the spec buttons switches the class. Your own class keeps reading your talents and stats; another class uses the default talents and has no "Now" column.

## 1.0.12
- Protection: the optimized presets (Optimal, Tank, No crafts) no longer pick Sentinel's Plate Legguards (Warsong Gulch PvP reputation). You can still choose them by hand.

## 1.0.11
- **Warlock**: new Affliction, Demonology and Destruction routes, in the addon and on the web guide. A Warlock character gets the Warlock specs; on the web, a Class / spec dropdown (Warrior: Protection, Fury · Warlock: Affliction, Demonology, Destruction).
- Warlock model: 17% spell hit cap against level 63 bosses; Suppression (read from your talents) counts for up to 5%. Spell power, Shadow and Fire damage, spell crit (Intellect, gear and Devastation for Destruction) and EP with the WoW Forever BiS List weights of each spec.
- Warlock presets: WoW Forever BiS List, wowtbc.gg, **Optimal: EP with hit** and **No crafts or AH: EP with hit**. The optimizer compares a staff with a one-hand + off-hand (a staff leaves the off hand empty).
- Warlock route: Dreadmist / Deathmist (T0.5) steps and new quest and reputation steps (Royal Seal of Eldre'Thalas, Timbermaw, Infernal Lasso and others). The WoWSims link opens the Warlock sim.
- Protection: weapon procs now count in EP (WoW Forever BiS List estimate): Ironfoe goes from 53.8 to 87.7 EP. Persuader is a confirmed Blacksmithing craft: in the Optimal preset it ties with Ironfoe (its 1% hit frees another slot). New Protection weapons: Flurry Axe and Iceblade Hacker.
- Fury: Ironfoe's proc counts in EP too (646.8 EP, as in WoW Forever BiS List). Persuader stays the main-hand pick.

## 1.0.10
- Web guide redesign: the route is a quest-log timeline by phase, underline tabs, a compact header on phones (meters side by side) and the character-sheet view from 900 px wide.

## 1.0.9
- Optimize tab: counts the enchants your items really have (before, it assumed the guide's enchants, so Defense could show 440 when you were at 405).
- Optimize tab: alert for items without an enchant (**NO ENCHANT** on the row, the guide's suggested enchant in the tooltip and how much Defense the guide enchants would add).
- Optimize tab: rings and trinkets you already wear are no longer marked as SWAP when the best pair is the same in a different order.

## 1.0.8
- New **Optimize** tab ("Optimize current gear"): reads what you have equipped, in your bags and in the bank (open the bank once so it is remembered) and builds the best set from it: as close as possible to 440 Defense and 8% hit (Fury: 8% hit), then the most EP. It marks which slots to swap and where each item is.
- Fix: choosing an item in an ignored slot (right-click) kept the slot ignored, so the stats did not change. Picking an item now turns the slot back on, in the addon and on the web guide.
- Ignored slots now say "IGNORED (stats not counted)" on the character sheet, and the hover preview counts them.

## 1.0.7
- New Protection preset **Balanced (no Defense cap)**, imported from a WoWSims build: Lionheart Helm, Valiant's Waistguard, Handcrafted Mastersmith Leggings, Furbolg Berserker's Boots, Heroism pieces, Ironfoe and The Immovable Object. About 368 Defense and 8.3% hit: more threat and damage, for when you are not the main tank.

## 1.0.6
- Resistance presets are now strictly pre-raid: no items crafted from the new raid's recipes (Hyjal artisan tier, such as Sabatons of Glory and Grovekeeper Spaulders), no raid reputations (The Watchers), no raid quests (Ocean's Breeze needs Molten Core) and no recipes missing from Forever (Sandstalker).
- Max Nature resistance: 128 · Max Fire resistance: 128, both with 440 Defense and 6-8% hit (+15 with the cloak enchant).

## 1.0.5
- Gear data updated with the latest WoW Forever BiS List and wowtbc.gg lists (21 Nov 2026): new picks such as Legguards of Heroism, Ironfoe and Draconian Deflector (Protection), Flurry Axe and Dragon's Call (Fury).
- Protection EP uses the new WFB tank weights (agility, dodge, parry, block value and armor are worth more).
- New Protection presets: **Max Nature resistance** and **Max Fire resistance**. Both keep 440 Defense and 6-8% hit, then pick the gear with the most resistance.
- Stats panel shows Nature and Fire resistance.
- New route steps: Zul'Farrak, Sunken Temple, The Watchers and Everlook reputations, Drakefire Amulet and other resistance-gear sources.

## 1.0.4
- Talents are now read correctly on the WoW Forever client, which uses the trait system (C_ClassTalents / C_Traits). Stats, the Defense cap and Fury crit use your real ranks instead of the defaults.
- Talents are matched by spell ID (Anticipation, Deflection, Shield Specialization, Cruelty), so it works in any client language.
- Toughness is no longer assumed: it does not exist in the Forever Warrior tree.
- Talent changes are picked up right away (TRAIT_CONFIG_UPDATED).
- `/difu talents` prints a short summary; full diagnostics only when nothing can be read.

## 1.0.3
- Gear is now the first tab, Route the second; bigger tab buttons with icons. The last tab used is remembered.
- Character sheet: each slot label shows the slot, the item name in its quality colour, its EP and a check mark when you own it.
- Route: step descriptions only mention the items you chose for the current spec (no Protection items in the Fury route).

## 1.0.2
- Link to the web guide: `## X-Website` in the .toc, new `/difu web` command and a discreet line in the Sync box.
- Readme files in English.

## 1.0.1
- `/difu talents` no longer throws an API error: talent reading works across client versions and prints diagnostics in chat.

## 1.0.0
- First public release: Warrior Protection and Fury, dependency-ordered route, up to 5 options per slot, caps optimizer (440 Def + 8% hit / 8% hit + EP), presets, stats panel, WoWSims link and sync with the web guide.
