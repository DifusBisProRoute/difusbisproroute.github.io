-- Difu'sBisProRoute core: state, auto-detection, route computation, import/export.
local ADDON, PR = ...
_G.DifusBisProRoute = PR

-- ---------------------------------------------------------------------------
-- API compatibility: Forever's client moved several item/reputation globals into C_ namespaces
-- ---------------------------------------------------------------------------
local CI = C_Item or {}
PR.GetItemCount = CI.GetItemCount or _G.GetItemCount or function() return 0 end
PR.GetItemInfo = CI.GetItemInfo or _G.GetItemInfo or function() return nil end
PR.IsEquippedItem = CI.IsEquippedItem or _G.IsEquippedItem or function() return false end
PR.GetItemIcon = CI.GetItemIconByID or _G.GetItemIcon or function() return nil end
function PR.FactionStanding(id)
  if C_Reputation and C_Reputation.GetFactionDataByID then
    local d = C_Reputation.GetFactionDataByID(id)
    if d then return d.reaction end
  end
  if _G.GetFactionInfoByID then
    local _, _, st = _G.GetFactionInfoByID(id)
    return st
  end
end
local GetItemCount, GetItemInfo, IsEquippedItem = PR.GetItemCount, PR.GetItemInfo, PR.IsEquippedItem

function PR.Err(e)
  print("|cffff5555Difu'sBisProRoute error:|r " .. tostring(e))
  if debugstack then print(debugstack(2, 3, 0)) end
end

-- ---------------------------------------------------------------------------
-- Strings
-- ---------------------------------------------------------------------------
PR.L = {
  es = {
    phPre = "Pre-BiS", phBis = "BiS (raid)", pgPre = "Optimizados Pre-BiS", preOpt = "Óptimo", preBud = "Económico (sin crafteos ni AH)", pgBis = "Optimizados BiS (Raid P1)", bisP = "BiS (validado en WoWSims)", bisOff = "BiS Ofensivo", bisBal = "BiS Balanceado (440 Def)", bisBal4 = "BiS Balanceado 400 Def (sin Anticipation)", flaskL = "Flask", wsOff = "Ofensivo", wsBal = "Balanceado", bisBal4Done = "BiS 400: %.1f%% de hit, %d de Defensa sin talentos (%d con los tuyos).", bisDone = "BiS de Raid P1 aplicado (el set que mejor simula en WoWSims).", bisOffDone = "BiS Ofensivo: %.1f%% de hit y máxima amenaza (sin exigir 440 de Defensa).", bisBalDone = "BiS Balanceado: %.1f%% de hit, 440+ Defensa y máximo EP de tanque.",
    title = "Difu'sBisProRoute", route = "Ruta", gear = "Equipo", sync = "Sincronizar", sim = "WoWSims", webTitle = "Web y actualizaciones (guía completa, novedades y descargas). Copia el enlace con Ctrl+C:", simTitle = "Copia este enlace (Ctrl+C) y pégalo en tu navegador: abre WoWSims (spec actual) con el set elegido (y los enchants si están activados).",
    next = "Siguiente paso", unlocks = "Desbloquea", complete = "Completar", skip = "Omitir", restore = "Restaurar",
    progress = "%d / %d pasos", auto = "auto", done = "Ruta completa", empty = "No hay pasos pendientes",
    requires = "Requiere", verify = "Verificar fuente en Wowhead",
    equipped = "Equipado", bags = "En bolsas", bank = "En el banco", have = "Lo tengo", target = "Objetivo",
    showDone = "Mostrar hechos", showSkipped = "Mostrar omitidos",
    exportTitle = "EXPORTAR: copia este texto (Ctrl+C) y pégalo en la guía web (Fuentes y progreso > Importar desde el juego). IMPORTAR: pulsa Limpiar, pega (Ctrl+V) el texto de la guía (Copiar para el juego) y pulsa Importar.", clear = "Limpiar",
    importTitle = "Pega aquí (Ctrl+V) el texto de la guía web (Copiar para el juego) y pulsa Importar.",
    import = "Importar", close = "Cerrar", imported = "Plan importado desde la guía web.", badImport = "Texto inválido: debe empezar con PR1;",
    autoDone = "Paso completado automáticamente: %s", reals = "Tarnished Undermine Real: %d",
    valor = "Battlegear of Valor: %d/8 piezas", help = "/difu - abrir/cerrar | /difu export | /difu import | /difu lang es|en | /difu scale 0.6-1.4 | /difu sim | /difu web | /difu talentos | /difu debug | /difu reset",
    reset = "Progreso de este personaje reiniciado.", notWarrior = "Difu'sBisProRoute está pensado para Warrior; los datos son de Protection.",
    wfb = "WFB", wtbc = "WTBC",
    capsT = "Caps de tanque", model = "Plan: ítems + enchants + tus talentos y stats base, sin buffs · vs jefe 63",
    defL = "Defensa", hitL = "Hit", expL = "Pericia", crushL = "Anti-crush", critImm = "Inmune a críticos del jefe", critN = "El jefe te crítica %.2f%%",
    sbN = "Con Shield Block: %.2f%%", missL = "Fallo", dodgeL = "Esquiva", parryL = "Parada", blockL = "Bloqueo", avoidL = "Evasión total",
    armorL = "Armadura", hpL = "Vida aprox.", cur = "actual", ifPick = "Si eliges este ítem:",
    bandSub = "Ruta pre-raid · WoW Forever", balP = "Balanced (sin cap de Defensa)", balDone = "Preset Balanced: %d de Defensa y %.1f%% de hit (no llega al cap de 440).", pgRes = "Resistencias (440 Def + 6-8% hit)", resNR = "Máx. resistencia a Naturaleza", resFR = "Máx. resistencia a Fuego", resDone = "Preset de resistencias: %d de resistencia, %.1f%% de hit y %d de Defensa. Capa: Enchant Cloak - Greater Nature/Fire Resistance (+15).", natL = "Resist. Naturaleza", fireL = "Resist. Fuego", secRes = "Resistencias", bandSubF = "Ruta pre-raid DPS (dual wield) · WoW Forever", specProt = "Protection", specFury = "Fury", capsF = "Caps de Fury", modelF = "Ítems + enchants + Cruelty · Humano, sin buffs · vs jefe 63", secCapsF = "Caps", secOffF = "Daño", secMiscF = "Armas y vida", critTot = "Crítico total", apTot = "Poder de ataque", strT = "Fuerza", agiT = "Agilidad", mhL = "DPS mano derecha", ohL = "DPS mano izquierda", hitNoteF = "8%% = tope de especiales (blancos DW: 27%%) · máx. pre-raid: %.1f%%", expNoteF = "23.5 EP por 1%% hasta 6.5%%", expNoteB = "Cap de BiS: 5%% de pericia = el jefe no esquiva ni para tus golpes", talentsLiveF = "Talentos de tu personaje: Cruelty %d/5", talentsDefF = "No se pudieron leer tus talentos: se asume Cruelty 5/5", maxHitF = "Óptimo: 8% hit + EP", maxHitDoneF = "Preset Óptimo: %.1f%% de hit y máximo EP", nocraftPF = "Sin crafteos ni AH: 8% hit + EP", nocraftDoneF = "Preset Sin crafteos ni AH: %.1f%% de hit y máximo EP", pgOptF = "Optimizados (8% hit + máximo EP)", setOn = "Set activo: %s", secCaps = "Caps", secAvoid = "Evasión", secSurv = "Supervivencia", maxHit = "Óptimo (8% hit + 440 Def)", maxHitDone = "Preset Óptimo: %.1f%% de hit, 440+ Defensa y máximo EP", secOff = "Amenaza (EP)", tankP = "Tanque: 8% hit + 440 Def (aguante)", nocraftP = "Sin crafteos ni AH: 8% hit + 440 Def", nocraftDone = "Preset Sin crafteos ni AH: %.1f%% de hit con 440+ Defensa", presetPick = "Elegir preset...", pgLists = "Listas BiS", pgOpt = "Optimizados (8% hit + 440 Def)", pgMine = "Mis presets", dmgP = "Daño: 8% hit + 440 Def (máx. amenaza)", dmgDone = "Preset Daño: %.1f%% de hit, 440+ Defensa y máxima amenaza (sacrifica algo de aguante)", tankDone = "Preset Tanque: %.1f%% de hit, 440+ Defensa y máximo aguante/armadura", strL = "Fuerza (equipo)", apL = "Poder de ataque (equipo)", critL = "Crítico total", epL = "EP (pesos WFB)",
    hitNote = "Tope, no mínimo · máx. pre-raid: %.1f%% con 440 Def (preset Óptimo)", maxHp = "Vida máxima", now = "Ahora", plan = "Plan",
    talentsLive = "Talentos de tu personaje: Anticipation %d/5 · Deflection %d/5 · Shield Spec %d/5",
    talentsDef = "No se pudieron leer tus talentos: se asume Anticipation 5/5 · Deflection 5/5 · Shield Spec 5/5", drL = "Reducción de daño", staL = "Aguante", bvL = "Valor de bloqueo", ignore = "Ignorar slot", optTab = "Optimizar", optTitle = "Optimizar equipo actual", rescan = "Escanear", optSub = "El mejor set con lo que tienes equipado, en las bolsas y en el banco: lo más cerca posible de 440 de Defensa y 8% de hit, luego más EP.", optSubF = "El mejor set con lo que tienes equipado, en las bolsas y en el banco: lo más cerca posible de 8% de hit, luego más EP.", optBankOk = "Banco: escaneado.", optBankNo = "Banco: sin escanear (abre tu banco una vez).", optBest = "Mejor set posible", optNow = "Equipado ahora", hitShort = "Hit", optSwap = "CAMBIAR", optNone = "Nada que sirva para este slot", locEq = "Equipado", locBags = "Bolsas", locBank = "Banco", optChanges = "%d cambios respecto a lo que llevas puesto.", optPending = "%d ítems aún cargando: pulsa Escanear en unos segundos.", noEnch = "SIN ENCANTAR", noEnchTip = "Encantamiento de la guía:", optMissEnch = "Alerta: %d ítems sin encantar (%s).", optMissDef = "Con los encantamientos de la guía sumarías +%d de Defensa (%d).", optHow = "Defensa y hit de ítems fuera de la guía se leen del tooltip (cliente en inglés).", offTag = "IGNORADO (no suma stats)", offHint = "Clic derecho para activarlo", slotHint = "Clic: cambiar entre las %d opciones. Clic derecho: ignorar slot.", later = "Después", laterT = "Para después", resume = "Retomar", change = "Cambiar (%d)", hide = "Ocultar",
    savePreset = "+ Guardar", presetName = "Nombre del preset:", presetSaved = "Preset guardado: %s", presetApplied = "Preset aplicado: %s",
    presetDel = "Preset borrado: %s", presetHint = "Clic: aplicar. Clic derecho: borrar.", blockedLater = "Lo que sigue depende de pasos que dejaste para después.",
  },
  en = {
    phPre = "Pre-BiS", phBis = "BiS (raid)", pgPre = "Optimized Pre-BiS", preOpt = "Optimal", preBud = "Budget (no crafts or AH)", pgBis = "Optimized BiS (Raid P1)", bisP = "BiS (validated in WoWSims)", bisOff = "BiS Offensive", bisBal = "BiS Balanced (440 Def)", bisBal4 = "BiS Balanced 400 Def (no Anticipation)", flaskL = "Flask", wsOff = "Offensive", wsBal = "Balanced", bisBal4Done = "BiS 400: %.1f%% hit, %d Defense without talents (%d with yours).", bisDone = "Raid P1 BiS applied (the set that sims best in WoWSims).", bisOffDone = "BiS Offensive: %.1f%% hit and max threat (440 Defense not required).", bisBalDone = "BiS Balanced: %.1f%% hit, 440+ Defense and max tank EP.",
    title = "Difu'sBisProRoute", route = "Route", gear = "Gear", sync = "Sync", sim = "WoWSims", webTitle = "Website and updates (full guide, news and downloads). Copy the link with Ctrl+C:", simTitle = "Copy this link (Ctrl+C) and paste it in your browser: it opens WoWSims (current spec) with the chosen set (and enchants when enabled).",
    next = "Next step", unlocks = "Unlocks", complete = "Complete", skip = "Skip", restore = "Restore",
    progress = "%d / %d steps", auto = "auto", done = "Route complete", empty = "No pending steps",
    requires = "Requires", verify = "Verify source on Wowhead",
    equipped = "Equipped", bags = "In bags", bank = "In bank", have = "I have it", target = "Target",
    showDone = "Show done", showSkipped = "Show skipped",
    exportTitle = "EXPORT: copy this text (Ctrl+C) and paste it in the web guide (Sources & progress > Import from the game). IMPORT: press Clear, paste (Ctrl+V) the text from the guide (Copy for the game) and press Import.", clear = "Clear",
    importTitle = "Paste (Ctrl+V) the text from the web guide (Copy for the game) and press Import.",
    import = "Import", close = "Close", imported = "Plan imported from the web guide.", badImport = "Invalid text: it must start with PR1;",
    autoDone = "Step completed automatically: %s", reals = "Tarnished Undermine Real: %d",
    valor = "Battlegear of Valor: %d/8 pieces", help = "/difu - toggle | /difu export | /difu import | /difu lang es|en | /difu scale 0.6-1.4 | /difu sim | /difu web | /difu talents | /difu debug | /difu reset",
    reset = "Progress for this character reset.", notWarrior = "Difu'sBisProRoute is built for Warriors; the data is for Protection.",
    wfb = "WFB", wtbc = "WTBC",
    capsT = "Tank caps", model = "Plan: items + enchants + your talents and base stats, unbuffed · vs boss 63",
    defL = "Defense", hitL = "Hit", expL = "Expertise", crushL = "Anti-crush", critImm = "Immune to boss crits", critN = "Boss crits you %.2f%%",
    sbN = "With Shield Block: %.2f%%", missL = "Miss", dodgeL = "Dodge", parryL = "Parry", blockL = "Block", avoidL = "Total avoidance",
    armorL = "Armor", hpL = "Approx. health", cur = "current", ifPick = "If you pick this item:",
    bandSub = "Pre-raid route · WoW Forever", balP = "Balanced (no Defense cap)", balDone = "Balanced preset: %d Defense and %.1f%% hit (below the 440 cap).", pgRes = "Resistances (440 Def + 6-8% hit)", resNR = "Max Nature resistance", resFR = "Max Fire resistance", resDone = "Resistance preset: %d resistance, %.1f%% hit and %d Defense. Cloak: Enchant Cloak - Greater Nature/Fire Resistance (+15).", natL = "Nature resistance", fireL = "Fire resistance", secRes = "Resistances", bandSubF = "Pre-raid DPS route (dual wield) · WoW Forever", specProt = "Protection", specFury = "Fury", capsF = "Fury caps", modelF = "Items + enchants + Cruelty · Human, unbuffed · vs boss 63", secCapsF = "Caps", secOffF = "Damage", secMiscF = "Weapons & health", critTot = "Total crit", apTot = "Attack power", strT = "Strength", agiT = "Agility", mhL = "Main-hand DPS", ohL = "Off-hand DPS", hitNoteF = "8%% = special attack cap (DW white: 27%%) · pre-raid max: %.1f%%", expNoteF = "23.5 EP per 1%% up to 6.5%%", expNoteB = "BiS cap: 5%% expertise = the boss cannot dodge or parry your hits", talentsLiveF = "Your talents: Cruelty %d/5", talentsDefF = "Could not read your talents: assuming Cruelty 5/5", maxHitF = "Optimal: 8% hit + EP", maxHitDoneF = "Optimal preset: %.1f%% hit and max EP", nocraftPF = "No crafts or AH: 8% hit + EP", nocraftDoneF = "No crafts / AH preset: %.1f%% hit and max EP", pgOptF = "Optimized (8% hit + max EP)", setOn = "Set bonus: %s", secCaps = "Caps", secAvoid = "Avoidance", secSurv = "Survival", maxHit = "Optimal (8% hit + 440 Def)", maxHitDone = "Optimal preset: %.1f%% hit, 440+ Defense and max EP", secOff = "Threat (EP)", tankP = "Tank: 8% hit + 440 Def (stamina)", nocraftP = "No crafts or AH: 8% hit + 440 Def", nocraftDone = "No crafts / AH preset: %.1f%% hit with 440+ Defense", presetPick = "Choose preset...", pgLists = "BiS lists", pgOpt = "Optimized (8% hit + 440 Def)", pgMine = "My presets", dmgP = "Damage: 8% hit + 440 Def (max threat)", dmgDone = "Damage preset: %.1f%% hit, 440+ Defense and max threat (gives up some stamina)", tankDone = "Tank preset: %.1f%% hit, 440+ Defense and max stamina/armor", strL = "Strength (gear)", apL = "Attack power (gear)", critL = "Total crit", epL = "EP (WFB weights)",
    hitNote = "A cap, not a minimum · pre-raid max: %.1f%% at 440 Def (Optimal preset)", maxHp = "Max health", now = "Now", plan = "Plan",
    talentsLive = "Your talents: Anticipation %d/5 · Deflection %d/5 · Shield Spec %d/5",
    talentsDef = "Could not read your talents: assuming Anticipation 5/5 · Deflection 5/5 · Shield Spec 5/5", drL = "Damage reduction", staL = "Stamina", bvL = "Block value", ignore = "Ignore slot", optTab = "Optimize", optTitle = "Optimize current gear", rescan = "Rescan", optSub = "The best set from what you have equipped, in your bags and in the bank: as close as possible to 440 Defense and 8% hit, then the most EP.", optSubF = "The best set from what you have equipped, in your bags and in the bank: as close as possible to 8% hit, then the most EP.", optBankOk = "Bank: scanned.", optBankNo = "Bank: not scanned yet (open your bank once).", optBest = "Best possible set", optNow = "Equipped now", hitShort = "Hit", optSwap = "SWAP", optNone = "Nothing usable for this slot", locEq = "Equipped", locBags = "Bags", locBank = "Bank", optChanges = "%d changes from what you are wearing.", optPending = "%d items still loading: press Rescan in a few seconds.", noEnch = "NO ENCHANT", noEnchTip = "Guide enchant:", optMissEnch = "Alert: %d items without an enchant (%s).", optMissDef = "The guide enchants would add +%d Defense (%d).", optHow = "Defense and hit of items outside the guide are read from the tooltip (English client).", offTag = "IGNORED (stats not counted)", offHint = "Right-click to turn it back on", slotHint = "Click: switch between the %d options. Right-click: ignore slot.", later = "Later", laterT = "Later", resume = "Resume", change = "Change (%d)", hide = "Hide",
    savePreset = "+ Save", presetName = "Preset name:", presetSaved = "Preset saved: %s", presetApplied = "Preset applied: %s",
    presetDel = "Preset deleted: %s", presetHint = "Click: apply. Right-click: delete.", blockedLater = "What comes next depends on steps you left for later.",
  },
}
-- Warlock strings
local function addL(lang, t) for k, v in pairs(t) do PR.L[lang][k] = v end end
addL("es", {
  cls_WARRIOR = "Warrior", cls_WARLOCK = "Warlock", cls_MAGE = "Mage", clsTip = "Clase a planear: elige una de la lista", clsYours = "tu clase",
  spec_arcane = "Arcano", spec_fire = "Fuego", spec_frost = "Escarcha", arcaneL = "Daño Arcano", frostL = "Daño de Escarcha",
  mageCritNote = "Crítico de talentos asumido: %s (+%d%%)",
  enchL = "Enchant", enchMissNow = "Tu pieza equipada en este slot no tiene enchant.", enchHasNow = "Tu pieza equipada en este slot ya tiene este enchant.", enchWrongNow = "Tu pieza equipada en este slot tiene otro enchant, no el de la guía.", enchWrongShort = "(otro)", enchMissShort = "(falta)", enchGuide = "guía", enchOther = "con enchant",
  spec_prot = "Prot", spec_fury = "Fury", spec_arms = "Armas", specN_arms = "Armas", spec_aff = "Afli", spec_demo = "Demo", spec_destro = "Destro",
  specN_aff = "Aflicción", specN_demo = "Demonología", specN_destro = "Destrucción",
  bandSubWL = "Ruta pre-raid de %s · WoW Forever", notSupported = "Difu'sBisProRoute tiene rutas para Warrior, Warlock y Mage; esta clase usa los datos de Warrior.",
  capsWL = "Caps de hechizos", modelWL = "Plan: ítems + enchants + tus talentos, sin buffs · vs jefe 63",
  hitWL = "Hit de hechizos", hitNoteWL = "Tope 17%%: %s %d/%d (%s) da %d%%, el equipo pone %.1f%%",
  talBuild = "del build", talentsReq = "Talentos del build: %s", talentsMiss = "En rojo: te falta. El Plan y los presets asumen que lo tienes.", talRead = "leído", talAssumed = "supuesto",
  talentsLiveWL = "Talentos leídos: %s",
  talentsDefWL = "No se pudieron leer tus talentos: se asume %s",
  secCapsWL = "Hit", secSpellWL = "Hechizos", secMiscWL = "Atributos",
  spL = "Poder de hechizos", shadowL = "Daño de Sombra", fireSpL = "Daño de Fuego", critWL = "Crítico de hechizos",
  intT = "Intelecto", spiT = "Espíritu", mp5L = "MP5", penL = "Penetración",
  pgOptWL = "Optimizados (17% hit + EP)", optWL = "Óptimo: EP con hit", nocraftWL = "Sin crafteos ni AH: EP con hit",
  doneWL = "Preset aplicado: %.1f%% hit · %d SP · %.1f%% crit · %d EP",
  ohTwo = "Vacía: el bastón usa las dos manos", optSubWL = "Mejor set con lo que tienes: lo más cerca del 17% de hit de hechizos, luego el máximo EP.",
})
addL("en", {
  cls_WARRIOR = "Warrior", cls_WARLOCK = "Warlock", cls_MAGE = "Mage", clsTip = "Class to plan: pick one from the list", clsYours = "your class",
  spec_arcane = "Arcane", spec_fire = "Fire", spec_frost = "Frost", arcaneL = "Arcane damage", frostL = "Frost damage",
  mageCritNote = "Assumed crit from talents: %s (+%d%%)",
  enchL = "Enchant", enchMissNow = "Your equipped piece in this slot has no enchant.", enchHasNow = "Your equipped piece in this slot already has this enchant.", enchWrongNow = "Your equipped piece in this slot has another enchant, not the guide's.", enchWrongShort = "(other)", enchMissShort = "(missing)", enchGuide = "guide", enchOther = "enchanted",
  spec_prot = "Prot", spec_fury = "Fury", spec_arms = "Arms", specN_arms = "Arms", spec_aff = "Affli", spec_demo = "Demo", spec_destro = "Destro",
  specN_aff = "Affliction", specN_demo = "Demonology", specN_destro = "Destruction",
  bandSubWL = "%s pre-raid route · WoW Forever", notSupported = "Difu'sBisProRoute has routes for Warrior, Warlock and Mage; this class uses the Warrior data.",
  capsWL = "Spell caps", modelWL = "Plan: items + enchants + your talents, unbuffed · vs level 63 boss",
  hitWL = "Spell hit", hitNoteWL = "17%% cap: %s %d/%d (%s) gives %d%%, gear brings %.1f%%",
  talBuild = "build", talentsReq = "Build talents: %s", talentsMiss = "In red: missing. The Plan and presets assume you have it.", talRead = "read", talAssumed = "assumed",
  talentsLiveWL = "Talents read: %s",
  talentsDefWL = "Could not read your talents: assuming %s",
  secCapsWL = "Hit", secSpellWL = "Spells", secMiscWL = "Attributes",
  spL = "Spell power", shadowL = "Shadow damage", fireSpL = "Fire damage", critWL = "Spell crit",
  intT = "Intellect", spiT = "Spirit", mp5L = "MP5", penL = "Penetration",
  pgOptWL = "Optimized (17% hit + EP)", optWL = "Optimal: EP with hit", nocraftWL = "No crafts or AH: EP with hit",
  doneWL = "Preset applied: %.1f%% hit · %d SP · %.1f%% crit · %d EP",
  ohTwo = "Empty: the staff uses both hands", optSubWL = "Best set from what you own: as close to 17% spell hit as possible, then the most EP.",
})
-- Paladin strings ("key@spec" overrides key for that spec)
addL("es", {
  cls_PALADIN = "Paladin", spec_holy = "Holy", spec_pprot = "Prot", spec_ret = "Retri",
  specN_holy = "Sagrado", specN_pprot = "Protección", specN_ret = "Reprensión",
  healL = "Sanación", secHealH = "Sanación", capsH = "Stats de Holy", modelH = "Plan: ítems + enchants, sin buffs (sanador: sin tope de hit)",
  pgOptH = "Optimizados (máximo EP)", optH = "Óptimo: máximo EP", nocraftH = "Sin crafteos ni AH: máximo EP",
  doneH = "Preset aplicado: %d de sanación · %.1f%% crit · %d MP5 · %d EP",
  ["model@pprot"] = "Plan: ítems + enchants + talentos del build (Anticipation 3, Deflection 5, Toughness 2, Precision 3), sin buffs · vs jefe 63",
  ["modelF@ret"] = "Plan: ítems + enchants + Precision 3 y Conviction 3, sin buffs · vs jefe 63",
  ["capsF@ret"] = "Caps de Reprensión", ["bandSubF@ret"] = "Ruta pre-raid de Paladín Reprensión · WoW Forever",
  ["bandSub@pprot"] = "Ruta pre-raid de Paladín Protección · WoW Forever",
  ["hitNote@pprot"] = "Precision 3 da 3%%: el equipo pone 5%% · máx. pre-raid: %.1f%% con 440 Def",
  ["hitNoteF@ret"] = "Tope 8%% (dos manos): Precision 3 da 3%% · máx. pre-raid: %.1f%%",
  ["maxHitDoneF@ret"] = "Preset Óptimo: %.1f%% de hit (con Precision 3) y máximo EP.",
  ["nocraftDoneF@ret"] = "Preset sin crafteos: %.1f%% de hit (con Precision 3) y máximo EP.",
  ["optSubWL@holy"] = "Mejor set con lo que tienes: el máximo EP de sanación.", ["pgOptWL@holy"] = "Optimizados (máximo EP)",
  ["optWL@holy"] = "Óptimo: máximo EP", ["nocraftWL@holy"] = "Sin crafteos ni AH: máximo EP",
  notSupported = "Difu'sBisProRoute tiene rutas para Warrior, Warlock, Mage y Paladin; esta clase usa los datos de Warrior.",
})
addL("en", {
  cls_PALADIN = "Paladin", spec_holy = "Holy", spec_pprot = "Prot", spec_ret = "Ret",
  specN_holy = "Holy", specN_pprot = "Protection", specN_ret = "Retribution",
  healL = "Healing", secHealH = "Healing", capsH = "Holy stats", modelH = "Plan: items + enchants, unbuffed (a healer has no hit cap)",
  pgOptH = "Optimized (most EP)", optH = "Optimal: most EP", nocraftH = "No crafts or AH: most EP",
  doneH = "Preset applied: %d healing · %.1f%% crit · %d MP5 · %d EP",
  ["model@pprot"] = "Plan: items + enchants + build talents (Anticipation 3, Deflection 5, Toughness 2, Precision 3), unbuffed · vs boss 63",
  ["modelF@ret"] = "Plan: items + enchants + Precision 3 and Conviction 3, unbuffed · vs boss 63",
  ["capsF@ret"] = "Retribution caps", ["bandSubF@ret"] = "Retribution Paladin pre-raid route · WoW Forever",
  ["bandSub@pprot"] = "Protection Paladin pre-raid route · WoW Forever",
  ["hitNote@pprot"] = "Precision 3 gives 3%%: gear brings 5%% · pre-raid max: %.1f%% at 440 Def",
  ["hitNoteF@ret"] = "8%% cap (two-hander): Precision 3 gives 3%% · pre-raid max: %.1f%%",
  ["maxHitDoneF@ret"] = "Optimal preset: %.1f%% hit (with Precision 3) and the most EP.",
  ["nocraftDoneF@ret"] = "No-craft preset: %.1f%% hit (with Precision 3) and the most EP.",
  ["optSubWL@holy"] = "Best set from what you own: the most healing EP.", ["pgOptWL@holy"] = "Optimized (most EP)",
  ["optWL@holy"] = "Optimal: most EP", ["nocraftWL@holy"] = "No crafts or AH: most EP",
  notSupported = "Difu'sBisProRoute has routes for Warrior, Warlock, Mage and Paladin; this class uses the Warrior data.",
})
addL("es", {
  cls_DRUID = "Druid", cls_HUNTER = "Hunter", cls_PRIEST = "Priest", cls_ROGUE = "Rogue", cls_SHAMAN = "Shaman",
  spec_bal = "Balance", spec_fdps = "Feral", spec_bear = "Oso", spec_drst = "Resto", spec_bm = "Bestias", spec_mm = "Puntería", spec_sv = "Superv.",
  spec_disc = "Disc", spec_hpri = "Sagrado", spec_shad = "Sombra", spec_assa = "Asesinato", spec_comb = "Combate", spec_subt = "Sutileza",
  spec_ele = "Elemental", spec_enh = "Mejora", spec_rsham = "Resto",
  specN_bal = "Equilibrio", specN_fdps = "Feral (DPS)", specN_bear = "Feral (tanque)", specN_drst = "Restauración", specN_bm = "Dominio de bestias",
  specN_mm = "Puntería", specN_sv = "Supervivencia", specN_disc = "Disciplina", specN_hpri = "Sagrado", specN_shad = "Sombra", specN_assa = "Asesinato",
  specN_comb = "Combate", specN_subt = "Sutileza", specN_ele = "Elemental", specN_enh = "Mejora", specN_rsham = "Restauración",
  natureL = "Daño de Naturaleza", talBuildX = "Talentos del build (WFB): %s",
  ["model@x"] = "Plan: ítems + enchants + talentos del build, sin buffs · vs jefe 63", ["modelF@x"] = "Plan: ítems + enchants + talentos del build, sin buffs · vs jefe 63",
  ["modelWL@x"] = "Plan: ítems + enchants + talentos del build, sin buffs · vs jefe 63", ["capsF@x"] = "Caps", ["capsWL@x"] = "Caps de hechizos",
  ["hitNote@x"] = "Tope 8%% (talentos del build incluidos) · máx. pre-raid: %.1f%% con la Defensa más alta posible",
  ["hitNoteF@x"] = "Tope 8%% de especiales (talentos del build incluidos) · máx. pre-raid: %.1f%%",
  ["hitNoteWL@x"] = "Tope 17%%: %s %d/%d (%s) dan %d%% · el equipo pone %.1f%%",
  ["bandSub@x"] = "Ruta pre-raid · WoW Forever", ["bandSubF@x"] = "Ruta pre-raid · WoW Forever",
  notSupported = "Difu'sBisProRoute tiene rutas para todas las clases.",
})
addL("en", {
  cls_DRUID = "Druid", cls_HUNTER = "Hunter", cls_PRIEST = "Priest", cls_ROGUE = "Rogue", cls_SHAMAN = "Shaman",
  spec_bal = "Balance", spec_fdps = "Feral", spec_bear = "Bear", spec_drst = "Resto", spec_bm = "BM", spec_mm = "MM", spec_sv = "Survival",
  spec_disc = "Disc", spec_hpri = "Holy", spec_shad = "Shadow", spec_assa = "Assassin", spec_comb = "Combat", spec_subt = "Subtlety",
  spec_ele = "Elemental", spec_enh = "Enhance", spec_rsham = "Resto",
  specN_bal = "Balance", specN_fdps = "Feral (DPS)", specN_bear = "Feral (Tank)", specN_drst = "Restoration", specN_bm = "Beast Mastery",
  specN_mm = "Marksmanship", specN_sv = "Survival", specN_disc = "Discipline", specN_hpri = "Holy", specN_shad = "Shadow", specN_assa = "Assassination",
  specN_comb = "Combat", specN_subt = "Subtlety", specN_ele = "Elemental", specN_enh = "Enhancement", specN_rsham = "Restoration",
  natureL = "Nature damage", talBuildX = "Build talents (WFB): %s",
  ["model@x"] = "Plan: items + enchants + build talents, unbuffed · vs boss 63", ["modelF@x"] = "Plan: items + enchants + build talents, unbuffed · vs boss 63",
  ["modelWL@x"] = "Plan: items + enchants + build talents, unbuffed · vs boss 63", ["capsF@x"] = "Caps", ["capsWL@x"] = "Spell caps",
  ["hitNote@x"] = "8%% cap (build talents included) · pre-raid max: %.1f%% at the highest Defense possible",
  ["hitNoteF@x"] = "8%% special-attack cap (build talents included) · pre-raid max: %.1f%%",
  ["hitNoteWL@x"] = "17%% cap: %s %d/%d (%s) give %d%% · gear brings %.1f%%",
  ["bandSub@x"] = "Pre-raid route · WoW Forever", ["bandSubF@x"] = "Pre-raid route · WoW Forever",
  notSupported = "Difu'sBisProRoute has routes for every class.",
})
local SCHOOL_L = { aff = "shadowL", demo = "fireSpL", destro = "fireSpL", arcane = "arcaneL", fire = "fireSpL", frost = "frostL", holy = "healL" }
function PR.T(key)
  if key == "schoolL" then key = SCHOOL_L[PR.spec] or "fireSpL" end -- the damage school of the current caster spec
  local L = PR.L[PR.lang] or PR.L.en
  local o = PR.spec and (L[key .. "@" .. PR.spec] or PR.L.en[key .. "@" .. PR.spec]) -- per-spec wording (Paladin)
  if not o and PR.spec and PR.XSPEC and PR.XSPEC[PR.spec] then o = L[key .. "@x"] or PR.L.en[key .. "@x"] end -- generated specs
  if o then return o end
  return L[key] or PR.L.en[key] or key
end

-- pick a localized / faction-specific value from the generated data
function PR.tx(v)
  if v == nil then return "" end
  if type(v) == "string" then return v end
  if v.A or v.H then v = v[PR.faction] or v.A end
  if type(v) == "string" then return v end
  return v[PR.lang] or v.es or v.en or ""
end

-- ---------------------------------------------------------------------------
-- Auto-detection rules (IDs taken from the Forever quest/item database)
-- ---------------------------------------------------------------------------
PR.REALS = 226404
PR.VALOR_WR = { 16730, 16731, 16732, 16733, 16734, 16735, 16736, 16737 }
PR.VALOR_WL = { 16698, 16699, 16700, 16701, 16702, 16703, 16704, 16705 } -- Dreadmist Raiment
PR.VALOR_MG = { 16682, 16683, 16684, 16685, 16686, 16687, 16688, 16689 } -- Magister's Regalia
PR.VALOR_PAL = { 16853, 16854, 16855, 16856, 16857, 16858, 16859, 16860 } -- Lightforge Armor
PR.VALOR_X = { DRUID = { 16706, 16714, 16715, 16716, 16717, 16718, 16719, 16720 }, HUNTER = { 16674, 16675, 16676, 16677, 16678, 16679, 16680, 16681 },
  PRIEST = { 16690, 16691, 16692, 16693, 16694, 16695, 16696, 16697 }, ROGUE = { 16707, 16708, 16709, 16710, 16711, 16712, 16713, 16721 },
  SHAMAN = { 16666, 16667, 16668, 16669, 16670, 16671, 16672, 16673 } } -- Wildheart, Beaststalker, Devout, Shadowcraft, The Elements
PR.VALOR = PR.VALOR_WR
PR.AUTO = {
  key_dm      = { items = { 18249 } },
  key_scholo  = { items = { 13704 }, quests = { A = { 5505 }, H = { 5511 } } },
  key_ubrs    = { items = { 12344 }, quests = { 4743 } },
  ad_honored  = { rep = { 529, 6 } },
  eng         = { skill = { "Engineering", "Ingeniería", 300 } },
  q_hyjal     = { quests = { 93848 } },
  q_codex     = { quests = { 7499 } },
  q_dreams    = { quests = { 5944 } },
  q_gorewood  = { quests = { A = { 6187 }, H = { 6148 } } },
  q_head      = { quests = { 92446 } },
  q_revantusk = { quests = { 7862 } },
  rep_wsg     = { rep = { 890, 8 } },
  rep_av      = { rep = { A = { 730, 8 }, H = { 729, 8 } } },
  t0          = { valor = true },
  t1          = { quests = { A = { 8912 }, H = { 8920 } } },
  t2          = { quests = { 8928 } },
  t3          = { quests = { A = { 8937 }, H = { 8944 } } },
  t4          = { quests = { 8946 } },
  t5          = { quests = { 8950 } },
  t6          = { quests = { 9015 } },
  t7          = { quests = { A = { 8959 }, H = { 9022 } } },
  t8          = { quests = { 8961 } },
  t9          = { quests = { 8966, 8967, 8968, 8969 } },
  t10         = { quests = { 8989, 8990, 8991, 8992 } },
  t11         = { quests = { 8995 } },
  t12         = { quests = { A = { 9006 }, H = { 9013 } } },
}

-- ---------------------------------------------------------------------------
-- Indexes
-- ---------------------------------------------------------------------------
PR.NODE, PR.PH_RANK, PR.ITEM = {}, {}, {}
for i, n in ipairs(PR.NODES) do n.i = i; PR.NODE[n.id] = n end
for i, p in ipairs(PR.PHASES) do PR.PH_RANK[p.id] = i end
-- every option knows its spec and slot; PR.ITEM lists the current spec first, then the other one
for spec, list in pairs(PR.SPEC_SLOTS) do
  for _, sl in ipairs(list) do
    for _, o in ipairs(sl.opts) do o.spec = spec; o.slot = sl.k end
  end
end
-- Raid P1 lists: each slot takes the pre-raid slot's enchant when it has none
for spec, list in pairs(PR.SPEC_SLOTS_R or {}) do
  local pre = {}
  for _, sl in ipairs(PR.SPEC_SLOTS[spec] or {}) do pre[sl.k] = sl end
  for _, sl in ipairs(list) do
    if not sl.ench and pre[sl.k] then sl.ench = pre[sl.k].ench end
    for _, o in ipairs(sl.opts) do o.spec = spec; o.slot = sl.k end
  end
end
-- Tanks (BiS): Wild Leather Armor Kit (+4 Defense, +10 Stamina) can replace the chest / legs / hands / feet enchant.
-- sl.ench answers with the kit when the BiS preset picked it for that slot (PR.char.kit[spec][slot]).
-- Protection Warrior BiS (Offensive and Balanced) always wear Chillhowl's Dominion (+2% threat)
-- and Battleplate of Glory on head / shoulders / chest / feet
PR.BIS_FORCE = { prot = { hands = 279493, head = "set", shoulder = "set", chest = "set", feet = "set" } }
-- Balanced only: Amalgamation Splitter (its Split proc deals 3x damage from the front, where a tank stands)
PR.BIS_FORCE_BAL = { prot = { mainhand = 280207, hands = 280905 } }
-- "BiS Balanced 400": 400 Defense from gear alone (no Anticipation); Chillhowl's Dominion fits here
PR.BIS_FORCE_400 = { prot = { mainhand = 280207, hands = 279493 } }
PR.D400 = false
-- Protection Warrior wears plate only: drop leather/mail/cloth armor (WoWSims item database armorType);
-- their preset tags move to the slot's first plate option
-- also Prism of Duality (278304): a caster trinket, not for a Protection Warrior
PR.NON_PLATE = { prot = { 13404, 12927, 13532, 12464, 17750, 13526, 13530, 278935, 278977, 279503, 272395, 278304 } }
do
  for sp, ids in pairs(PR.NON_PLATE) do
    local bad = {}
    for _, id in ipairs(ids) do bad[id] = true end
    for _, m in ipairs({ PR.SPEC_SLOTS, PR.SPEC_SLOTS_R or {} }) do
      for _, sl in ipairs(m[sp] or {}) do
        local keep, gone = {}, {}
        for _, o in ipairs(sl.opts) do if bad[o.id] then gone[#gone + 1] = o else keep[#keep + 1] = o end end
        if #gone > 0 then
          sl.opts = keep
          local first
          for _, o in ipairs(keep) do if not o.xo then first = o; break end end
          first = first or keep[1]
          if first then
            first.bis = first.bis or {}
            for _, g in ipairs(gone) do
              for _, t in ipairs(g.bis or {}) do
                local has = false
                for _, x in ipairs(first.bis) do if x == t then has = true end end
                if not has then first.bis[#first.bis + 1] = t end
              end
            end
          end
        end
      end
    end
  end
end
-- WoWSims Forever Protection Warrior gear sets (Dec 30, 2026): Offensive / Balanced, Pre-BiS and BiS. Left out: Spaulders of Containment
-- (mail) and Premier High Warlord's Shield Wall (PvP rank); those slots keep the WoW Forever BiS List pick.
PR.WS_PROT = { pre = { wsO = { 12640, 15411, 287022, 272414, 226862, 12936, 226861, 276742, 13498, 287033, 272408, 19325, 272437, 22321, 11684, 19321, 18323 },
    wsB = { 12640, 275736, 226867, 272415, 226862, 226865, 226870, 272403, 13498, 287033, 272408, 19325, 272437, 18466, 11684, 19321, 18323 } },
  raid = { wsbO = { 278488, 278475, 278297, 278412, 280902, 278948, 280899, 278303, 278486, 278961, 278311, 280212, 18466, 272437, 280207, 272591, 278666 },
    wsbB = { 280904, 278475, 278297, 278550, 280902, 278549, 280899, 278303, 278486, 280906, 275981, 278311, 18466, 272437, 280207, 272591, 278666 } } }
PR.WS_PROT_KIT = { wsbB = { chest = true, legs = true, feet = true } } -- the Balanced BiS set uses Wild Leather Armor Kits there
do
  local SKIP = { [287022] = true, [272591] = true, [278488] = true, [278948] = true } -- mail, PvP rank, leather, leather
  local NEW = {
    [280902] = { id = 280902, n = "Breastplate of Glory", q = 4, req = { "raid_hyjal" }, bis = {}, src = { es = "Valdrus Blackthorne · Hyjal Summit", en = "Valdrus Blackthorne · Hyjal Summit" }, set = "Battlegear of Glory", st = { armor = 814, exp = 1.7, hit = 1.9, sta = 23, str = 22 } },
    [276742] = { id = 276742, n = "Girdle of Extracted Answers", q = 3, req = { "dun_new" }, bis = {}, src = { es = "The Questioner · Alcaz Prison", en = "The Questioner · Alcaz Prison" }, st = { armor = 313, sta = 15, str = 12 } } }
  local ORD = { "head", "neck", "shoulder", "back", "chest", "wrist", "hands", "waist", "legs", "feet", "finger1", "finger2", "trinket1", "trinket2", "mainhand", "offhand", "ranged" }
  local function copy(t) if type(t) ~= "table" then return t end local r = {}; for k, v in pairs(t) do r[k] = copy(v) end; return r end
  local function find(id)
    if NEW[id] then return NEW[id] end
    for _, m in ipairs({ PR.SPEC_SLOTS_R or {}, PR.SPEC_SLOTS }) do
      for _, list in pairs(m) do for _, sl in ipairs(list) do for _, o in ipairs(sl.opts) do if o.id == id then return o end end end end
    end
  end
  for _, pt in ipairs({ { "pre", "wsO" }, { "pre", "wsB" }, { "raid", "wsbO" }, { "raid", "wsbB" } }) do -- fixed order (same as the web)
    local ph, tag = pt[1], pt[2]
    local ids = PR.WS_PROT[ph][tag]
    local L = (ph == "pre" and PR.SPEC_SLOTS or PR.SPEC_SLOTS_R or {}).prot or {}
    do
      for i, id in ipairs(ids) do
        local sl
        for _, s in ipairs(L) do if s.k == ORD[i] then sl = s end end
        if sl and not SKIP[id] then
          local o
          for _, x in ipairs(sl.opts) do if x.id == id then o = x end end
          if not o then local src = find(id); if src then o = copy(src); o.bis = {}; o.pe = nil; o.fac = nil; o.xo = 1; sl.opts[#sl.opts + 1] = o end end -- extra (xo): only these presets use it, not the optimizer
          if o then
            o.bis = o.bis or {}
            local has = false
            for _, b in ipairs(o.bis) do if b == tag then has = true end end
            if not has then o.bis[#o.bis + 1] = tag end
          end
        end
      end
    end
  end
end
function PR.ApplyWSProt(tag)
  PR.ApplyTag((PR.BIS() and "wfbR" or "wfb") .. PR.faction)
  PR.ApplyTag(tag)
  if PR.BIS() and PR.KitOn() then
    PR.char.kit = PR.char.kit or {}
    local t = {}; for k, v in pairs(PR.WS_PROT_KIT[tag] or {}) do t[k] = v end
    PR.char.kit[PR.spec] = t
  end
end
PR.KIT_ENCH = { n = "Wild Leather Armor Kit", ws = 8719, st = { def = 4, sta = 10 } }
PR.KIT_SLOTS = { chest = true, legs = true, hands = true, feet = true }
PR.KIT_SPECS = { prot = true, pprot = true, bear = true }
PR.KIT_SUSPEND = false
function PR.KitOn() return PR.BIS() and PR.KIT_SPECS[PR.spec] and PR.useEnchants and true or false end
function PR.KitSel(k)
  if PR.KIT_SUSPEND or not PR.KitOn() then return false end
  local t = PR.char and PR.char.kit and PR.char.kit[PR.spec]
  return t and t[k] and true or false
end
for spec in pairs(PR.KIT_SPECS) do
  for _, sl in ipairs((PR.SPEC_SLOTS_R or {})[spec] or {}) do
    if PR.KIT_SLOTS[sl.k] then
      sl._ench0 = sl.ench; sl.ench = nil
      setmetatable(sl, { __index = function(t, key) if key == "ench" then return PR.KitSel(t.k) and PR.KIT_ENCH or rawget(t, "_ench0") end end })
    end
  end
end
-- +threat items: Chillhowl's Dominion (+2% threat). 1% threat = 30 threat EP (AP = 1), from WoWSims Prot Warrior:
-- 2006 TPS with the BiS Offensive set, +200 AP = +133 TPS, so 2% (40 TPS) = 60 AP
PR.THR_EP = 30
for _, list in pairs(PR.SPEC_SLOTS_R or {}) do
  for _, sl in ipairs(list) do for _, o in ipairs(sl.opts) do if o.id == 279493 then o.thr = 2 end end end
end
-- gear phase: "pre" = pre-raid route, "bis" = Raid P1 (each phase keeps its own picks)
function PR.BIS() return PR.char ~= nil and PR.char.phase == "bis" end
PR.spec = "prot"
-- melee DPS specs (Fury Warrior, Retribution Paladin) share the melee model
PR.MELEE_SPECS = { fury = true, ret = true, arms = true }
function PR.IsFury(spec) return PR.MELEE_SPECS[spec or PR.spec] or false end
-- caster specs (Warlock, Mage and the Holy Paladin healer share the spell model; "WL" kept as the internal name)
PR.WL_SPECS = { aff = true, demo = true, destro = true, arcane = true, fire = true, frost = true, holy = true }
PR.MAGE_SPECS = { arcane = true, fire = true, frost = true }
PR.PAL_SPECS = { holy = true, pprot = true, ret = true }
function PR.IsWL(spec) return PR.WL_SPECS[spec or PR.spec] or false end
function PR.IsMage(spec) return PR.MAGE_SPECS[spec or PR.spec] or false end
function PR.IsPal(spec) return PR.PAL_SPECS[spec or PR.spec] or false end
function PR.IsHeal(spec) spec = spec or PR.spec; return spec == "holy" or (PR.XSPEC and PR.XSPEC[spec] and PR.XSPEC[spec].kind == "healer") or false end
function PR.XS(spec) return PR.XSPEC and PR.XSPEC[spec or PR.spec] end
-- specs offered to this character (the class decides)
PR.CLASS_SPECS = { WARRIOR = { "prot", "fury", "arms" }, WARLOCK = { "aff", "demo", "destro" }, MAGE = { "arcane", "fire", "frost" }, PALADIN = { "holy", "pprot", "ret" } }
PR.CLASS_ORDER = { "WARRIOR", "WARLOCK", "MAGE", "PALADIN" }
-- Druid, Hunter, Priest, Rogue, Shaman: their specs come from PR.XSPEC (Data.lua)
PR.X_ORDER = { DRUID = { "bal", "fdps", "bear", "drst" }, HUNTER = { "bm", "mm", "sv" }, PRIEST = { "disc", "hpri", "shad" },
  ROGUE = { "assa", "comb", "subt" }, SHAMAN = { "ele", "enh", "rsham" } }
for _, cls in ipairs({ "DRUID", "HUNTER", "PRIEST", "ROGUE", "SHAMAN" }) do
  PR.CLASS_SPECS[cls] = PR.X_ORDER[cls]; PR.CLASS_ORDER[#PR.CLASS_ORDER + 1] = cls
  for _, k in ipairs(PR.X_ORDER[cls]) do
    local c = PR.XSPEC and PR.XSPEC[k]
    if c and c.kind == "melee" then PR.MELEE_SPECS[k] = true end
    if c and (c.kind == "caster" or c.kind == "healer") then PR.WL_SPECS[k] = true end
  end
end
function PR.SpecClass(spec) local x = PR.XSPEC and PR.XSPEC[spec]; if x then return string.upper(x.cls) end
  return PR.PAL_SPECS[spec] and "PALADIN" or PR.MAGE_SPECS[spec] and "MAGE" or PR.WL_SPECS[spec] and "WARLOCK" or "WARRIOR" end
function PR.PlayerClass() local _, cls = UnitClass and UnitClass("player"); return cls end
-- the supported class you play (another class falls back to Warrior)
function PR.MyClass() local c = PR.PlayerClass(); return PR.CLASS_SPECS[c] and c or "WARRIOR" end
-- the class whose route you are looking at: your own by default, any supported class on demand
function PR.ViewClass()
  if PR.spec and PR.SPEC_SLOTS[PR.spec] and PR.char then return PR.SpecClass(PR.spec) end
  return PR.MyClass()
end
-- planning another class than the one you play: no live talents or stats for it
function PR.OtherClass() return PR.SpecClass(PR.spec) ~= PR.MyClass() end
function PR.ClassSpecs(cls)
  cls = cls or PR.ViewClass()
  return PR.CLASS_SPECS[cls] or PR.CLASS_SPECS.WARRIOR, cls
end
function PR.IndexItems()
  wipe(PR.ITEM)
  local order = { PR.spec }
  for sp in pairs(PR.SPEC_SLOTS) do if sp ~= PR.spec then order[#order + 1] = sp end end
  for _, sp in ipairs(order) do
    for _, sl in ipairs(PR.SPEC_SLOTS[sp]) do
      for _, o in ipairs(sl.opts) do if not PR.ITEM[o.id] then PR.ITEM[o.id] = o end end
    end
  end
  for _, list in pairs(PR.SPEC_SLOTS_R or {}) do
    for _, sl in ipairs(list) do
      for _, o in ipairs(sl.opts) do if not PR.ITEM[o.id] then PR.ITEM[o.id] = o end end
    end
  end
end
-- Resistance presets (Protection) swap in resistance enchants; any other preset restores the normal ones
function PR.SetEnchMode(m)
  local ov = m and PR.ENCH_OV and PR.ENCH_OV[m]
  for _, sl in ipairs(PR.SPEC_SLOTS.prot or {}) do
    if sl.base == nil then sl.base = sl.ench or false end
    sl.ench = (ov and ov[sl.k]) or sl.base or nil
  end
  local was = PR.char and PR.char.encho or nil
  if PR.char then PR.char.encho = ov and m or nil end
  if PR.InvalidateOpt and was ~= (ov and m or nil) then PR.InvalidateOpt() end
end
-- switch spec: slots, item index, per-spec selection table (PR.char.sel keeps pointing at the active one)
function PR.ApplySpec(spec)
  if not PR.SPEC_SLOTS[spec] then spec = PR.ClassSpecs(PR.MyClass())[1] end
  PR.spec = spec
  PR.SLOTS = (PR.BIS() and PR.SPEC_SLOTS_R and PR.SPEC_SLOTS_R[spec]) or PR.SPEC_SLOTS[spec]
  PR.IndexItems()
  if PR.char then
    if PR.char.spec ~= spec then PR.char.lastPre = nil end
    PR.char.spec = spec
    PR.char.lastSpec = PR.char.lastSpec or {}
    PR.char.lastSpec[PR.SpecClass(spec)] = spec
    PR.char.selBySpec = PR.char.selBySpec or {}
    local sk = PR.BIS() and ("R:" .. spec) or spec
    PR.char.selBySpec[sk] = PR.char.selBySpec[sk] or {}
    PR.char.sel = PR.char.selBySpec[sk]
  end
  PR.SetEnchMode(nil)
  if PR.InvalidateOpt then PR.InvalidateOpt() end
  if PR.SwapNodes then PR.SwapNodes() end
end
PR.IndexItems()

-- T0.5 steps name Warrior pieces: show the Warlock ones (Dreadmist / Deathmist) for a Warlock spec
local WL_SWAP = { { "Battlegear of Valor (T0)", "Dreadmist Raiment (T0)" }, { "Battlegear of Valor", "Dreadmist Raiment" },
  { "Pauldrons + Sabatons of Heroism", "Deathmist Leggings" }, { "Faceguard + Chestguard of Heroism", "Deathmist Mask" },
  { "Wristguards of Heroism", "Deathmist Bracers" }, { "Waistguard of Heroism", "Deathmist Belt + Deathmist Wraps" },
  { "Boots, Legplates y Spaulders of Valor", "Dreadmist Sandals, Leggings y Mantle" }, { "Boots, Legplates and Spaulders of Valor", "Dreadmist Sandals, Leggings and Mantle" },
  { "Belt y Gauntlets of Valor", "Dreadmist Belt y Dreadmist Wraps" }, { "Belt and Gauntlets of Valor", "Dreadmist Belt and Dreadmist Wraps" },
  { "Helm + Breastplate of Valor", "Dreadmist Mask + Dreadmist Robe" }, { "Bracers of Valor", "Dreadmist Bracers" },
  { " Si usas Boots of Valor como pies, las pierdes aqui.", "" }, { " Si usas Boots of Valor como pies, las pierdes aquí.", "" },
  { " If you wear Boots of Valor, you lose them here.", "" } }
local WL_T0 = { es = "Cada paso T0.5 consume la pieza T0 (Dreadmist Raiment) del mismo slot. Las piezas caen en LBRS, UBRS, Scholomance y Stratholme: confirma en Wowhead dónde cae cada una.",
  en = "Each T0.5 step uses up the T0 piece (Dreadmist Raiment) of the same slot. The pieces drop in LBRS, UBRS, Scholomance and Stratholme: check each one on Wowhead." }
local function plainReplace(t, a, b)
  local i = 1
  while true do
    local x, y = t:find(a, i, true)
    if not x then return t end
    t = t:sub(1, x - 1) .. b .. t:sub(y + 1); i = x + #b
  end
end
local function swapText(v)
  if type(v) == "string" then for _, p in ipairs(WL_SWAP) do v = plainReplace(v, p[1], p[2]) end return v end
  if type(v) == "table" then local o = {}; for k, x in pairs(v) do o[k] = swapText(x) end return o end
  return v
end
local MG_SWAP = { { "Battlegear of Valor (T0)", "Magister's Regalia (T0)" }, { "Battlegear of Valor", "Magister's Regalia" },
  { "Pauldrons + Sabatons of Heroism", "Sorcerer's Leggings + Sorcerer's Sandals" }, { "Faceguard + Chestguard of Heroism", "Sorcerer's Crown + Sorcerer's Robes" },
  { "Wristguards of Heroism", "Sorcerer's Bindings" }, { "Waistguard of Heroism", "Sorcerer's Belt + Sorcerer's Gauntlets" },
  { "Boots, Legplates y Spaulders of Valor", "Magister's Boots, Leggings y Mantle" }, { "Boots, Legplates and Spaulders of Valor", "Magister's Boots, Leggings and Mantle" },
  { "Belt y Gauntlets of Valor", "Magister's Belt y Magister's Gloves" }, { "Belt and Gauntlets of Valor", "Magister's Belt and Magister's Gloves" },
  { "Helm + Breastplate of Valor", "Magister's Crown + Magister's Robes" }, { "Bracers of Valor", "Magister's Bindings" },
  { " Si usas Boots of Valor como pies, las pierdes aqui.", "" }, { " Si usas Boots of Valor como pies, las pierdes aquí.", "" },
  { " If you wear Boots of Valor, you lose them here.", "" } }
local MG_T0 = { es = "Cada paso T0.5 consume la pieza T0 (Magister's Regalia) del mismo slot. Las piezas caen en LBRS, UBRS, Scholomance y Stratholme: confirma en Wowhead dónde cae cada una.",
  en = "Each T0.5 step uses up the T0 piece (Magister's Regalia) of the same slot. The pieces drop in LBRS, UBRS, Scholomance and Stratholme: check each one on Wowhead." }
local PAL_SWAP = { { "Battlegear of Valor (T0)", "Lightforge Armor (T0)" }, { "Battlegear of Valor", "Lightforge Armor" },
  { "Pauldrons + Sabatons of Heroism", "Soulforge shoulders + boots + legs" }, { "Faceguard + Chestguard of Heroism", "Soulforge helm + chest" },
  { "Wristguards of Heroism", "Soulforge bracers" }, { "Waistguard of Heroism", "Soulforge belt + gloves" },
  { "Boots, Legplates y Spaulders of Valor", "Lightforge Boots, Legplates y Spaulders" }, { "Boots, Legplates and Spaulders of Valor", "Lightforge Boots, Legplates and Spaulders" },
  { "Belt y Gauntlets of Valor", "Lightforge Belt y Lightforge Gauntlets" }, { "Belt and Gauntlets of Valor", "Lightforge Belt and Lightforge Gauntlets" },
  { "Helm + Breastplate of Valor", "Lightforge Helm + Lightforge Breastplate" }, { "Bracers of Valor", "Lightforge Bracers" },
  { " Si usas Boots of Valor como pies, las pierdes aqui.", "" }, { " Si usas Boots of Valor como pies, las pierdes aquí.", "" },
  { " If you wear Boots of Valor, you lose them here.", "" } }
local PAL_T0 = { es = "Cada paso T0.5 consume la pieza T0 (Lightforge Armor) del mismo slot. Soulforge tiene tres versiones (Radiant = Retri, Merciful = Holy, Divine Will = Prot): elige la caja de tu spec. Las piezas T0 caen en LBRS, UBRS, Scholomance y Stratholme.",
  en = "Each T0.5 step uses up the T0 piece (Lightforge Armor) of the same slot. Soulforge comes in three versions (Radiant = Ret, Merciful = Holy, Divine Will = Prot): pick the box for your spec. T0 pieces drop in LBRS, UBRS, Scholomance and Stratholme." }
local X_T0 = { DRUID = { "Wildheart Raiment", "Feralheart Raiment" }, HUNTER = { "Beaststalker Armor", "Beastmaster Armor" },
  PRIEST = { "Vestments of the Devout", "Vestments of the Virtuous" }, ROGUE = { "Shadowcraft Armor", "Darkmantle Armor" }, SHAMAN = { "The Elements", "The Five Thunders" } }
local function xSwap(cls)
  local t0, t5 = X_T0[cls][1], X_T0[cls][2]
  return { { "Battlegear of Valor (T0)", t0 .. " (T0)" }, { "Battlegear of Valor", t0 },
    { "Pauldrons + Sabatons of Heroism", t5 .. ": shoulders + boots + legs" }, { "Faceguard + Chestguard of Heroism", t5 .. ": head + chest" },
    { "Wristguards of Heroism", t5 .. ": wrists" }, { "Waistguard of Heroism", t5 .. ": waist + hands" },
    { "Boots, Legplates y Spaulders of Valor", t0 .. ": pies, piernas y hombros" }, { "Boots, Legplates and Spaulders of Valor", t0 .. ": boots, legs and shoulders" },
    { "Belt y Gauntlets of Valor", t0 .. ": cintura y manos" }, { "Belt and Gauntlets of Valor", t0 .. ": waist and hands" },
    { "Helm + Breastplate of Valor", t0 .. ": head + chest" }, { "Bracers of Valor", t0 .. ": wrists" },
    { " Si usas Boots of Valor como pies, las pierdes aqui.", "" }, { " Si usas Boots of Valor como pies, las pierdes aquí.", "" }, { " If you wear Boots of Valor, you lose them here.", "" } }
end
local function xT0(cls)
  local t0, t5 = X_T0[cls][1], X_T0[cls][2]
  return { es = "Cada paso T0.5 (" .. t5 .. ") consume la pieza T0 (" .. t0 .. ") del mismo slot. Las piezas T0 caen en LBRS, UBRS, Scholomance y Stratholme.",
    en = "Each T0.5 step (" .. t5 .. ") uses up the T0 piece (" .. t0 .. ") of the same slot. T0 pieces drop in LBRS, UBRS, Scholomance and Stratholme." }
end
local function swapWith(list, v)
  if type(v) == "string" then for _, p in ipairs(list) do v = plainReplace(v, p[1], p[2]) end return v end
  if type(v) == "table" then local o = {}; for k, x in pairs(v) do o[k] = swapWith(list, x) end return o end
  return v
end
local NODE_ORIG = {}
function PR.SwapNodes()
  local mage, pal = PR.IsMage(), PR.IsPal()
  local wl = PR.SpecClass(PR.spec) ~= "WARRIOR"
  local xc = X_T0[PR.SpecClass(PR.spec)] and PR.SpecClass(PR.spec)
  local list, t0 = xc and xSwap(xc) or pal and PAL_SWAP or mage and MG_SWAP or WL_SWAP, xc and xT0(xc) or pal and PAL_T0 or mage and MG_T0 or WL_T0
  for _, n in ipairs(PR.NODES) do
    if n.id:match("^t%d+$") then
      NODE_ORIG[n.id] = NODE_ORIG[n.id] or { title = n.title, desc = n.desc }
      local o = NODE_ORIG[n.id]
      n.title = wl and swapWith(list, o.title) or o.title
      n.desc = wl and (n.id == "t0" and t0 or swapWith(list, o.desc)) or o.desc
    end
  end
end

-- ---------------------------------------------------------------------------
-- Game queries
-- ---------------------------------------------------------------------------
local function questDone(id)
  if PR.char and PR.char.turnedIn[id] then return true end
  if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then return C_QuestLog.IsQuestFlaggedCompleted(id) and true or false end
  if IsQuestFlaggedCompleted then return IsQuestFlaggedCompleted(id) and true or false end
  return false
end
PR.questDone = questDone

function PR.Owned(id)
  if IsEquippedItem(id) then return "equipped" end
  local bags = GetItemCount(id) or 0
  if bags > 0 then return "bags" end
  local all = GetItemCount(id, true) or 0
  if all > bags or (PR.char and PR.char.bank[id]) then return "bank" end
  return nil
end

function PR.CountReals()
  return GetItemCount(PR.REALS, true) or 0
end

function PR.ValorCount()
  local c = 0
  for _, id in ipairs(PR.VALOR_X[PR.SpecClass(PR.spec)] or PR.IsPal() and PR.VALOR_PAL or PR.IsMage() and PR.VALOR_MG or PR.IsWL() and PR.VALOR_WL or PR.VALOR_WR) do if PR.Owned(id) then c = c + 1 end end
  return c
end

local function repAtLeast(factionID, standing)
  local st = PR.FactionStanding(factionID)
  return st ~= nil and st >= standing
end

local function skillAtLeast(n1, n2, value)
  if not GetNumSkillLines then return false end
  for i = 1, GetNumSkillLines() do
    local name, isHeader, _, rank = GetSkillLineInfo(i)
    if not isHeader and (name == n1 or name == n2) and (rank or 0) >= value then return true end
  end
  return false
end

local function list(v)
  if not v then return {} end
  if v.A or v.H then return v[PR.faction] or {} end
  return v
end

local function rawAuto(id)
  local r = PR.AUTO[id]
  if not r then return false end
  for _, q in ipairs(list(r.quests)) do if questDone(q) then return true end end
  for _, it in ipairs(r.items or {}) do if PR.Owned(it) then return true end end
  local rp = r.rep and (r.rep.A and r.rep[PR.faction] or r.rep)
  if rp and rp[1] and repAtLeast(rp[1], rp[2]) then return true end
  if r.skill and skillAtLeast(r.skill[1], r.skill[2], r.skill[3]) then return true end
  if r.valor and PR.ValorCount() >= 8 then return true end
  return false
end

-- auto-done set: direct detection, then propagate to prerequisites of done steps
function PR.ComputeAuto()
  local auto = {}
  for _, n in ipairs(PR.NODES) do if rawAuto(n.id) then auto[n.id] = true end end
  local changed = true
  while changed do
    changed = false
    for _, n in ipairs(PR.NODES) do
      if auto[n.id] then
        for _, d in ipairs(n.deps) do
          if not auto[d] then auto[d] = true; changed = true end
        end
      end
    end
  end
  PR.auto = auto
  return auto
end

-- ---------------------------------------------------------------------------
-- Selection, ownership, route
-- ---------------------------------------------------------------------------
function PR.SetPhase(ph)
  if not PR.char or (PR.char.phase or "pre") == ph then return end
  PR.char.phase = ph; PR.char.lastPre = nil
  PR.ApplySpec(PR.spec)
end
-- Up to 5 regular options per slot. Resistance-only items (xo) stay hidden unless a resist preset
-- selected them; the selected item is always listed so the slot can show it.
function PR.OptsFor(sl)
  local out, id, found, extra = {}, PR.char and PR.char.sel[sl.k], false, nil
  for _, o in ipairs(sl.opts) do
    if not o.fac or o.fac == PR.faction then
      if not o.xo and #out < 6 then
        out[#out + 1] = o
        if o.id == id then found = true end
      elseif o.id == id and not extra then
        extra = o
      end
    end
  end
  if not found and extra then out[#out + 1] = extra end
  return out
end

-- Resistance presets (Protection): 440 Defense, 6-8% hit, then max Nature / Fire resistance
function PR.ApplyRes(kind)
  local set = PR.RES_SETS and PR.RES_SETS[kind]
  if not set then return end
  set = set[PR.faction] or set -- one set per faction (1.0.19)
  PR.SetEnchMode(kind)
  for k, id in pairs(set) do PR.char.sel[k] = id; PR.char.off[k] = nil end
  local c = PR.Calc()
  return kind == "nr" and c.nr or c.fr, c.hit, c.D
end

local function hasTag(o, tag)
  for _, b in ipairs(o.bis or {}) do if b == tag then return true end end
  return false
end
PR.hasTag = hasTag

function PR.Selected(sl)
  local opts, id = PR.OptsFor(sl), PR.char.sel[sl.k]
  for _, o in ipairs(opts) do if o.id == id then return o end end
  local tag = (PR.BIS() and "wfbR" or "wfb") .. PR.faction
  for _, o in ipairs(opts) do if hasTag(o, tag) then return o end end
  return opts[1]
end

function PR.ApplyTag(tag)
  PR.char.fmode = PR.char.fmode or {}; PR.char.fmode[PR.spec] = "ep"
  if PR.BIS() and PR.char.kit then PR.char.kit[PR.spec] = nil end -- reference lists use their own enchants
  for _, sl in ipairs(PR.SLOTS) do
    local pair = (sl.k == "finger2" and "finger1") or (sl.k == "trinket2" and "trinket1") or nil
    -- WoWSims sets may use an item past the slot's first 6 options: look through all of them
    local pool = PR.OptsFor(sl)
    if tag:sub(1, 2) == "ws" then pool = {}; for _, o in ipairs(sl.opts) do if not o.fac or o.fac == PR.faction then pool[#pool + 1] = o end end end
    for _, o in ipairs(pool) do
      if hasTag(o, tag) and not (pair and tag == "wsb" and PR.char.sel[pair] == o.id) then PR.char.sel[sl.k] = o.id; break end
    end
  end
end
-- Best hit while keeping the 440 defense cap (DP over slots on item defense, capped at what is needed).
-- Memoized: the result only depends on faction, talents, enchants and ignored slots, never on the
-- current selection, so hovering/clicking items reuses it instead of re-running the DP.
PR.optCache = {}
function PR.InvalidateOpt() PR.optCache = {} end
local function optKey(u, mode, noCraft)
  local R = PR.Ranks()
  local t = { PR.spec, PR.BIS() and "R" or "P", PR.faction or "?", u and 1 or 0, mode or "ep", noCraft and "nc" or "all", R.anticip, PR.useEnchants and 1 or 0, (PR.WLRanks()), PR.D400 and "d400" or "" }
  for _, sl in ipairs(PR.SLOTS) do if PR.char.off[sl.k] then t[#t + 1] = sl.k end end
  return table.concat(t, "|")
end

-- mode "ep" (default) = WFB stat weights · "tank" = the original version: only Stamina + armor
-- noCraft: only looted / quest / vendor / reputation items (nothing crafted, nothing from the Auction House)
PR.CRAFT_REQ = { craft = true, craft_eng = true, bs = true, plans = true, eng = true, ah = true, lw = true, prof_bs = true }
function PR.IsCraftOrAH(o)
  if o.boe then return true end -- Bind on Equip: sold on the Auction House
  for _, r in ipairs(o.req or {}) do if PR.CRAFT_REQ[r] then return true end end
  return false
end
local runOpt
-- WoW Forever "Natural" flasks (they work in the raid zones only, so BiS phase): +30 Stamina and 2% hit, crit, expertise or haste
PR.FLASKS = { { k = "acc", id = 274273, n = "Flask of Natural Accuracy", st = { hit = 2 } }, { k = "aggr", id = 274274, n = "Flask of Natural Aggression", st = { crit = 2 } },
  { k = "prec", id = 274275, n = "Flask of Natural Precision", st = { exp = 2 } }, { k = "swift", id = 274276, n = "Flask of Natural Swiftness", st = { haste = 2 } } }
PR.FLASK_TRY = nil -- flask the optimizer is evaluating (lowers the hit / expertise caps the gear must reach)
function PR.FlaskOn() return PR.BIS() and not PR.IsWL() end
function PR.FlaskMode() return (PR.char and PR.char.fmode and PR.char.fmode[PR.spec]) or "ep" end
function PR.FlaskEP(f, mode)
  local c, h
  if PR.IsFury() then local W = PR.MEL().W; c, h = W.crit or 0, W.haste or 0
  elseif mode == "off" then c, h = PR.OffEP({ st = { crit = 1 } }, "head"), PR.OffEP({ st = { haste = 1 } }, "head")
  elseif mode == "dmg" then c, h = PR.OFFW.crit or 0, PR.OFFW.haste or 0
  elseif mode == "tank" then c, h = 0, 0
  else local W = PR.TK().W or {}; c, h = W.crit or 0, W.haste or 0 end
  return (f.st.crit or 0) * c + (f.st.haste or 0) * h
end
-- flask for a finished set: missing hit first, then missing expertise, else the crit or haste flask worth more EP
function PR.PickFlask(hit, hitCap, exp, expCap, mode)
  local F = PR.FLASKS
  if hit < hitCap - 1e-6 then return F[1] end
  if expCap > 0 and exp < expCap - 1e-6 then return F[3] end
  if PR.FlaskEP(F[4], mode) > PR.FlaskEP(F[1 + 1], mode) then return F[4] end
  return F[2]
end
-- cached optimizer result, or nil (never runs the DP: used by the stats sheet on every repaint)
function PR.PeekOpt(useUnverified, mode, noCraft) return PR.optCache[optKey(useUnverified, mode, noCraft)] end
local optimizeHit0
-- optimizer with flasks (DPS, BiS): run the gear DP once per flask that changes the caps (none / Accuracy / Precision);
-- the crit/haste flask rides on the "none" run. Tanks keep the caps from gear: in WoWSims the hit-flask Balanced set
-- traded 4% threat and 3% more damage taken for 800 HP (Dec 30, 2026).
function PR.OptimizeHit(useUnverified, mode, noCraft)
  if not PR.FlaskOn() or PR.IsWL() then return optimizeHit0(useUnverified, mode, noCraft) end
  local ck = "F|" .. optKey(useUnverified, mode, noCraft)
  if PR.optCache[ck] then return PR.optCache[ck] end
  -- tanks keep the caps from gear when they can; only when gear alone misses a cap do they try the hit / expertise flask
  if not PR.IsFury() then
    local r0 = optimizeHit0(useUnverified, mode, noCraft)
    if r0 and r0.h >= (r0.hc or 0) and r0.e >= (r0.ec or 0) and r0.d >= (r0.need or 0) then
      r0.flask = PR.PickFlask(1e9, 0, 1e9, 0, mode); PR.optCache[ck] = r0; return r0
    end
  end
  local tries = { false, PR.FLASKS[1] }
  if PR.ExpOn() then tries[3] = PR.FLASKS[3] end
  local best, bk
  for _, f in ipairs(tries) do
    PR.FLASK_TRY = f or nil
    local ok, r = pcall(optimizeHit0, useUnverified, mode, noCraft)
    PR.FLASK_TRY = nil
    if not ok then error(r) end
    if r then
      local fl = f or PR.PickFlask(1e9, 0, 1e9, 0, mode)
      local key = { (r.d >= (r.need or 0)) and 1 or 0, (r.h >= (r.hc or 0)) and 1 or 0, (r.e >= (r.ec or 0)) and 1 or 0, r.score + PR.FlaskEP(fl, mode) }
      local better = not bk
      if not better then for i = 1, 4 do if key[i] ~= bk[i] then better = key[i] > bk[i]; break end end end
      if better then best, bk = r, key; best.flask = fl end
    end
  end
  PR.optCache[ck] = best
  return best
end
optimizeHit0 = function(useUnverified, mode, noCraft)
  local ck = optKey(useUnverified, mode, noCraft) .. "|" .. (PR.FLASK_TRY and PR.FLASK_TRY.k or "")
  if PR.optCache[ck] then return PR.optCache[ck] end
  local res = runOpt(useUnverified, mode, noCraft, nil)
  if PR.IsFury() then
    -- also try forcing each 2-piece set bonus (Devilsaur = +2% hit), keep the better result
    for name, sb in pairs(PR.SET_BONUS or {}) do
      local forced, n = {}, 0
      for _, sl in ipairs(PR.SLOTS) do
        if not PR.char.off[sl.k] then
          for _, o in ipairs(PR.OptsFor(sl)) do
            if not o.xo and not o.noopt and o.set == name and not (noCraft and PR.IsCraftOrAH(o)) and (useUnverified or not o.verify) then forced[sl.k] = o; n = n + 1; break end
          end
        end
      end
      if n >= sb.need then
        local r = runOpt(useUnverified, mode, noCraft, { forced = forced, st = sb.st })
        if r and (r.h > res.h or (r.h == res.h and ((r.e or 0) > (res.e or 0) or ((r.e or 0) == (res.e or 0) and r.score > res.score)))) then res = r end
      end
    end
  end
  PR.optCache[ck] = res
  return res
end

-- cands (optional): slotKey -> list of options to use instead of the guide's ("Optimize current" tab)
-- Protection: Battlegear of Heroism bonuses that count (WoW Forever BiS List): 4 pieces = proc heal + 10 rage
-- (est. 4.7 EP), 6 pieces = +20 Strength. The 2 and 3 piece bonuses (resistances, HP5) have no tank weight.
PR.PROT_SETS = { ["Battlegear of Heroism"] = { { need = 4, pe = 4.7 }, { need = 6, st = { str = 20 } } } }
function PR.ProtSetBonus(cnt)
  local st, pe = {}, 0
  for name, list in pairs(PR.TK().sets) do
    for _, b in ipairs(list) do
      if (cnt[name] or 0) >= b.need then
        pe = pe + (b.pe or 0)
        for k, v in pairs(b.st or {}) do st[k] = (st[k] or 0) + v end
      end
    end
  end
  return st, pe
end
-- Protection "Damage" preset: after 440 Def + 8% hit, maximize threat/damage. WFB offensive tank weights in AP units;
-- trinket effects (po) measured in WoWSims as TPS gained vs an empty slot (1 AP = 0.57 TPS).
PR.OFFW = { str = 2.29, agi = 2.44, ap = 1, crit = 22.3, exp = 82.1 }
-- BiS Offensive: Protection Warrior = its threat weights; Protection Paladin = Retribution weights; Bear = Feral (DPS) weights
local offEPRaw
function PR.OffEP(o, k)
  if PR.spec == "prot" then return PR.OffP(o, k) end -- OffP already counts the threat
  return offEPRaw(o, k) + (o.thr or 0) * PR.THR_EP
end
offEPRaw = function(o, k)
  if PR.spec == "prot" then return PR.OffP(o, k) end
  local W
  if PR.spec == "pprot" then W = PR.EPW_R
  elseif PR.XSPEC and PR.XSPEC.fdps then
    W = {}; for a, b in pairs(PR.XSPEC.fdps.W) do W[a] = b end; W.exp = PR.XSPEC.fdps.expW or 0
  else return PR.EP(o, k) end
  local e, st = 0, o.st or {}
  for a, b in pairs(W) do e = e + (st[a] or 0) * b end
  return e
end
-- DPS / healer BiS = the set that sims best in WoWSims: WFB's Raid P1 list, except the specs in PR.BIS_OPT (Fury)
-- BiS caps for melee DPS and tanks: 8% hit AND 5% expertise (raid gear reaches it); tanks Balanced also 440 Defense
PR.EXP_BIS = { "fury", "arms", "ret", "fdps", "assa", "comb", "subt", "enh", "prot", "pprot", "bear" }
function PR.ExpOn() return PR.BIS() and PR.InList(PR.EXP_BIS, PR.spec) end
function PR.ExpCap() return PR.BIS() and 5 or 6.5 end
function PR.ApplyBis(kind)
  PR.char.fmode = PR.char.fmode or {}; PR.char.fmode[PR.spec] = (kind == "bisoff") and "off" or "ep"
  if kind == "bis" and not PR.InList(PR.BIS_OPT, PR.spec) and not PR.InList(PR.EXP_BIS, PR.spec) then PR.ApplyTag("wfbR" .. PR.faction); return end
  if kind == "bisbal4" then
    PR.D400 = true
    local ok, h = pcall(PR.ApplyMaxHit, nil)
    PR.D400 = false
    if not ok then error(h) end
    return h
  end
  return PR.ApplyMaxHit(kind == "bisoff" and "off" or nil)
end
function PR.InList(t, v) for _, x in ipairs(t or {}) do if x == v then return true end end return false end
local offPRaw
function PR.OffP(o, k) return offPRaw(o, k) + (o.thr or 0) * PR.THR_EP end
offPRaw = function(o, k)
  if o.po then return o.po end
  local e, st = 0, o.st or {}
  for w, x in pairs(PR.OFFW) do e = e + (st[w] or 0) * x end
  if k == "mainhand" and o.dps then e = e + o.dps * 5.26 end
  return e
end
local function protSetEP(c)
  local TK = PR.TK()
  local st, pe = PR.ProtSetBonus({ [TK.track] = c })
  for k, v in pairs(st) do pe = pe + v * (TK.W[k] or 0) end
  return pe
end
-- stat k given by the tracked set's bonuses at c pieces (Deathbone 2 = +3 Defense counts for the cap)
local function trackStat(sets, name, c, k)
  local v = 0
  for _, b in ipairs((sets or {})[name or ""] or {}) do if c >= b.need then v = v + ((b.st and b.st[k]) or 0) end end
  return v
end
local function melSetEP(c)
  local M = PR.MEL()
  local e = 0
  for _, b in ipairs(M.sets[M.track or ""] or {}) do
    if c >= b.need then e = e + (b.pe or 0); for k, v in pairs(b.st or {}) do e = e + v * (M.W[k] or 0) end end
  end
  return e
end
-- drop states another one beats on every axis: same set count / 2H flag, >= Defense, >= hit, >= expertise and higher score.
-- Done one axis at a time (the others equal), which keeps the DP small with the expertise dimension.
local pdim
local function cmpStates(a, b)
  local av, bv = a[pdim] or 0, b[pdim] or 0
  if av ~= bv then return av > bv end
  if a.score ~= b.score then return a.score > b.score end
  return (a._k or 0) < (b._k or 0)
end
local function prunePass(dp, dim)
  pdim = dim
  local groups = {}
  for _, v in pairs(dp) do
    local g = ((((v.c or 0) * 2 + (v.two and 1 or 0)) * 256 + (dim == "d" and 0 or v.d)) * 512 + (dim == "h" and 0 or v.h)) * 128 + (dim == "e" and 0 or (v.e or 0))
    local t = groups[g]
    if t then t[#t + 1] = v else groups[g] = { v } end
  end
  local out, n = {}, 0
  for _, t in pairs(groups) do
    if #t == 1 then n = n + 1; out[n] = t[1]
    else
      table.sort(t, cmpStates)
      local bs = -math.huge
      for i = 1, #t do local v = t[i]; if v.score > bs then n = n + 1; out[n] = v; bs = v.score end end
    end
  end
  return out
end
function PR.PruneDP(dp) return prunePass(prunePass(prunePass(dp, "d"), "h"), "e") end
local runOptCore
runOpt = function(...)
  local was = PR.KIT_SUSPEND
  PR.KIT_SUSPEND = true
  local ok, r = pcall(runOptCore, ...)
  PR.KIT_SUSPEND = was
  if not ok then error(r, 0) end
  return r
end
runOptCore = function(useUnverified, mode, noCraft, variant, cands)
  local fury, wl = PR.IsFury(), PR.IsWL()
  local TK, ML = PR.TK(), PR.MEL()
  local casterSet = wl and PR.CaSet() or nil
  local mageSets = casterSet ~= nil -- Mage (Sorcerer's Regalia) and Holy (Soulforge) EP count their set bonuses
  -- tracked set: Protection counts Heroism (Warrior) / Deathbone (Paladin: its Defense counts for the cap), Retribution counts Soulforge
  local TRK = fury and ML.track or (not wl and TK.track) or nil
  local TSETS = fury and ML.sets or TK.sets
  local setsOn
  if fury then setsOn = TRK ~= nil
  elseif wl then setsOn = false
  else setsOn = mode ~= "tank" or trackStat(TSETS, TRK, 9, "def") > 0 end
  local SETN = mageSets and casterSet or TRK
  local R = cands and PR.LiveRanks() or PR.Ranks() -- Optimize tab: your real talents; presets: the build's
  local tal = TK.tal(R)
  local enchDef = 0
  if PR.useEnchants and not cands then -- owned items already carry their real enchant
    for _, sl in ipairs(PR.SLOTS) do
      if not PR.char.off[sl.k] and sl.ench and sl.ench.st and sl.ench.st.def then enchDef = enchDef + sl.ench.st.def end
    end
  end
  local need = (fury or wl or mode == "off") and 0 or (PR.D400 and math.max(0, 100 - enchDef)) or math.max(0, TK.M.defCap - 300 - tal.a * 4 - enchDef)
  -- hit cap for gear = cap - hit from talents (Precision)
  local FT = PR.FLASK_TRY
  local HC = math.max(0, math.floor(((wl and PR.WLGearCap(cands and true) or fury and (ML.M.hitCap - ML.hitTal(R)) or (TK.M.hitCap - tal.h)) - (FT and FT.st.hit or 0)) * 10 + 0.5))
  -- state key: defense (capped at need) * 1000 + hit tenths (capped). Nodes keep a parent pointer
  -- instead of copying the whole pick table (no per-state garbage).
  local h0 = variant and variant.st.hit or 0
  local nh0 = math.min(HC, math.floor(h0 * 10 + 0.5))
  local EC = (not wl and PR.ExpOn()) and math.max(0, math.floor((PR.ExpCap() - (FT and FT.st.exp or 0)) * 10 + 0.5)) or 0 -- expertise tenths (BiS: 5%)
  local dp = { [nh0] = { d = 0, h = nh0, e = 0, exp = 0, c = 0, hit = h0, score = fury and h0 * (ML.W.hit or 0) or 0 } }
  -- 1) each slot's options and their score, computed once (not once per DP state)
  local plan = {}
  local kitOn = PR.KitOn() and not cands
  local keepWS = PR.BIS() and PR.WS_BIS and PR.WS_BIS[PR.spec] and mode ~= "tank" and not cands
  local wE = 0
  if EC > 0 then
    if fury then wE = ML.W.exp or 0
    elseif mode == "off" then wE = PR.OffEP({ st = { exp = 1 } }, "head")
    elseif mode == "dmg" then wE = PR.OFFW.exp or 0
    elseif mode ~= "tank" then wE = (TK.W and TK.W.exp) or 0 end
  end
  local capE = EC / 10
  for _, sl in ipairs(PR.SLOTS) do
    if not PR.char.off[sl.k] then
      local opts, filtered = cands and (cands[sl.k] or {}) or PR.OptsFor(sl), {}
      if not cands then
        for _, o in ipairs(opts) do if (useUnverified or not o.verify) and not o.xo and not o.noopt then filtered[#filtered + 1] = o end end
        if #filtered > 0 then opts = filtered end
      end
      if noCraft then
        local nc = {}
        for _, o in ipairs(opts) do if not PR.IsCraftOrAH(o) then nc[#nc + 1] = o end end
        opts = nc
      end
      if variant and variant.forced[sl.k] then opts = { variant.forced[sl.k] } end
      local fr = PR.BIS() and not variant and not cands and (((mode == nil or mode == "ep") and ((PR.D400 and PR.BIS_FORCE_400 or PR.BIS_FORCE_BAL)[PR.spec] or {})[sl.k]) or ((mode == "off" or mode == nil or mode == "ep") and (PR.BIS_FORCE[PR.spec] or {})[sl.k]))
      if fr then
        local setN = ((PR.RAID_SETS or {})[PR.spec] or {}).n
        local f = {}
        for _, o in ipairs(opts) do if (fr == "set" and o.set == setN) or (fr == "noset" and o.set ~= setN) or o.id == fr then f[#f + 1] = o end end
        if #f > 0 then opts = f end
      end
      local k, rows, maxDef = sl.k, {}, 0
      if kitOn and PR.KIT_SLOTS[k] and not wl then -- each option twice: own enchant / armor kit (item + kit - own enchant)
        local b, dl = (rawget(sl, "_ench0") and rawget(sl, "_ench0").st) or {}, {}
        for x, y in pairs(PR.KIT_ENCH.st) do dl[x] = (dl[x] or 0) + y end
        for x, y in pairs(b) do dl[x] = (dl[x] or 0) - y end
        local ex = {}
        for _, o in ipairs(opts) do
          local st = {}
          for x, y in pairs(o.st or {}) do st[x] = y end
          for x, y in pairs(dl) do st[x] = (st[x] or 0) + y end
          ex[#ex + 1] = setmetatable({ st = st, kit = 1 }, { __index = o })
        end
        local all = {}
        for _, o in ipairs(opts) do all[#all + 1] = o end
        for _, o in ipairs(ex) do all[#all + 1] = o end
        opts = all
      end
      for i, o in ipairs(opts) do
        local st = o.st or {}
        local sc = (mode == "tank" and ((st.sta or 0) + (st.armor or 0) / 20) or mode == "dmg" and (PR.OffP(o, k) + 0.01 * PR.EP(o, k)) or mode == "off" and (PR.OffEP(o, k) + 0.01 * PR.EP(o, k)) or PR.EP(o, k))
        if wl and k == "mainhand" and o.two and not cands and PR.useEnchants and sl.ench and sl.ench.st then
          sc = sc + PR.EPWL({ st = sl.ench.st }, PR.spec) -- only a staff takes the 2H enchant
        end
        sc = sc - (st.exp or 0) * wE -- expertise is valued below its cap only (added per state)
        if keepWS and hasTag(o, "wsb") then sc = sc + 1000 end -- keep WoWSims' simmed BiS item unless a cap needs the slot
        rows[i] = { o = o, id = o.id, kit = rawget(o, "kit"), sc = sc, def = st.def or 0, hit = st.hit or 0, exp = st.exp or 0, set = (o.set == SETN) and 1 or 0, two = (k == "mainhand") and (o.two and true or false) or nil }
        if (st.def or 0) > maxDef then maxDef = st.def or 0 end
      end
      plan[#plan + 1] = { sl = sl, k = k, rows = rows, maxDef = maxDef }
    end
  end
  -- 2) Defense still reachable from the slots left (set bonus Defense included): states that cannot reach the cap are dropped
  local suf = {}
  local setDefMax = setsOn and trackStat(TSETS, TRK, 9, "def") or 0
  suf[#plan + 1] = setDefMax
  for i = #plan, 1, -1 do suf[i] = suf[i + 1] + plan[i].maxDef end
  local bound = need > 0 and suf[1] >= need -- when the cap cannot be reached at all, keep everything (best Defense wins)
  for pi, P in ipairs(plan) do
    local k, rows, nx = P.k, P.rows, {}
    if #rows == 0 then nx = dp end
    for _, v in pairs(#rows > 0 and dp or {}) do
      if wl and k == "offhand" and v.two then -- staff: the off hand stays empty
        local key = ((((v.c or 0) * 2 + 1) * 256 + v.d) * 512 + v.h) * 128 + (v.e or 0)
        local cur = nx[key]
        if not cur or v.score > cur.score then nx[key] = v end
      end
      local vc, vexp = v.c or 0, v.exp or 0
      for _, r in ipairs((wl and k == "offhand" and v.two) and {} or rows) do
        if not ((k == "finger2" and v.f1 == r.id) or (k == "trinket2" and v.t1 == r.id) or (k == "offhand" and v.mh == r.id)) then -- one copy of each item
          local c = (setsOn or mageSets) and math.min(6, vc + r.set) or 0
          local dS, hS, eS = 0, 0, 0
          if setsOn and c ~= vc then
            dS = trackStat(TSETS, TRK, c, "def") - trackStat(TSETS, TRK, vc, "def")
            hS = trackStat(TSETS, TRK, c, "hit") - trackStat(TSETS, TRK, vc, "hit")
            eS = trackStat(TSETS, TRK, c, "exp") - trackStat(TSETS, TRK, vc, "exp")
          end
          local nd = math.min(need, v.d + r.def + dS)
          if not bound or nd + suf[pi + 1] >= need then
            local hit = v.hit + r.hit + hS
            local nh = math.min(HC, math.floor(hit * 10 + 0.5))
            local exp = vexp + r.exp + eS
            local ne = math.min(EC, math.floor(exp * 10 + 0.5))
            local score = v.score + r.sc
            if wE > 0 then score = score + wE * (math.min(capE, exp) - math.min(capE, vexp)) end
            local two = (k == "mainhand") and r.two or v.two
            local key = (((c * 2 + (two and 1 or 0)) * 256 + nd) * 512 + nh) * 128 + ne
            local cur = nx[key]
            if not cur or score > cur.score then
              nx[key] = { _k = key, d = nd, h = nh, e = ne, exp = exp, c = c, hit = hit, score = score, prev = v, slot = k, id = r.id, o = r.o, kit = r.kit, two = two,
                f1 = (k == "finger1") and r.id or v.f1, t1 = (k == "trinket1") and r.id or v.t1, mh = (k == "mainhand") and r.id or v.mh }
            end
          end
        end
      end
    end
    dp = PR.PruneDP(nx)
  end
  local best
  if setsOn then
    for _, v in pairs(dp) do
      if fury then v.score = v.score + melSetEP(v.c or 0)
      elseif mode == "tank" then -- Deathbone only tracked for its Defense
      elseif mode == "dmg" then v.score = v.score + ((v.c or 0) >= 6 and 20 * PR.OFFW.str or 0) + 0.01 * protSetEP(v.c or 0)
      elseif mode == "off" then v.score = v.score + 0.01 * protSetEP(v.c or 0)
      else v.score = v.score + protSetEP(v.c or 0) end
    end
  end
  if wl then -- EP + the value of hit up to the cap
    local HW, bv = PR.HitW_WL(), nil
    local W = PR.EPW_WL[PR.spec] or {}
    for _, v in pairs(dp) do
      local val = v.score + math.min(v.hit, HC / 10) * HW
      if mageSets then for k, x in pairs(PR.CasterSetBonus({ [SETN] = v.c or 0 })) do val = val + x * (W[k] or 0) end; val = val + PR.CasterSetPE({ [SETN] = v.c or 0 }) end
      if not bv or val > bv then bv, best = val, v end
    end
  end
  for _, v in pairs(wl and {} or dp) do
    if v.d >= need and (not best or v.h > best.h or (v.h == best.h and ((v.e or 0) > (best.e or 0) or ((v.e or 0) == (best.e or 0) and v.score > best.score)))) then best = v end
  end
  if not best then
    for _, v in pairs(wl and {} or dp) do
      if not best or v.d > best.d or (v.d == best.d and (v.h > best.h or (v.h == best.h and ((v.e or 0) > (best.e or 0) or ((v.e or 0) == (best.e or 0) and v.score > best.score))))) then best = v end
    end
  end
  local res = { d = best.d, h = best.h, e = best.e or 0, exp = best.exp or 0, hit = best.hit, score = best.score, pick = {}, pickO = {}, kit = {}, hc = HC, ec = EC, need = need }
  local n = best
  while n and n.slot do res.pick[n.slot] = n.id; res.pickO[n.slot] = n.o; if n.kit then res.kit[n.slot] = true end; n = n.prev end
  return res
end

-- best set from a given candidate list (owned items): closest to 440 Def, then 8% hit, then EP
function PR.RunOptimizer(cands)
  if not PR.FlaskOn() or not PR.IsFury() then return runOpt(false, "ep", false, nil, cands) end
  -- BiS phase, DPS: same flask choice as the presets (none / Accuracy / Precision, then crit or haste)
  local tries = { false, PR.FLASKS[1] }
  if PR.ExpOn() then tries[3] = PR.FLASKS[3] end
  local best, bk
  for _, f in ipairs(tries) do
    PR.FLASK_TRY = f or nil
    local ok, r = pcall(runOpt, false, "ep", false, nil, cands)
    PR.FLASK_TRY = nil
    if not ok then error(r) end
    if r then
      local fl = f or PR.PickFlask(1e9, 0, 1e9, 0, "ep")
      local key = { (r.h >= (r.hc or 0)) and 1 or 0, (r.e >= (r.ec or 0)) and 1 or 0, r.score + PR.FlaskEP(fl, "ep") }
      if not bk or key[1] > bk[1] or (key[1] == bk[1] and (key[2] > bk[2] or (key[2] == bk[2] and key[3] > bk[3]))) then best, bk = r, key; best.flask = fl end
    end
  end
  return best
end

function PR.ApplyMaxHit(mode, noCraft)
  local best = PR.OptimizeHit(false, mode, noCraft)
  for k, id in pairs(best.pick) do PR.char.sel[k] = id; PR.char.off[k] = nil end
  if PR.KitOn() then PR.char.kit = PR.char.kit or {}; PR.char.kit[PR.spec] = best.kit or {} end
  -- total hit for the messages: gear + hit from build talents (Paladin Precision)
  local R = PR.Ranks()
  if PR.IsWL() then return best.hit end
  return best.hit + (PR.IsFury() and PR.MEL().hitTal(R) or PR.TK().tal(R).h)
end

function PR.SavePreset(name)
  local sel = {}
  for _, sl in ipairs(PR.SLOTS) do sel[sl.k] = PR.Selected(sl).id end
  if not name or name == "" then name = "Preset " .. (#PR.char.presets + 1) end
  local kit = nil
  if PR.KitOn() and PR.char.kit and PR.char.kit[PR.spec] then kit = {}; for a, b in pairs(PR.char.kit[PR.spec]) do kit[a] = b end end
  table.insert(PR.char.presets, { name = name, faction = PR.faction, spec = PR.spec, phase = PR.char.phase or "pre", sel = sel, kit = kit })
  return name
end
function PR.ApplyPreset(i)
  local p = PR.char.presets[i]
  if p then for k, v in pairs(p.sel) do PR.char.sel[k] = v end end
  if p and p.kit and PR.KitOn() then PR.char.kit = PR.char.kit or {}; local t = {}; for a, b in pairs(p.kit) do t[a] = b end; PR.char.kit[PR.spec] = t end
  return p
end

function PR.Has(id) return PR.char.have[id] or PR.Owned(id) ~= nil end

-- ---------------------------------------------------------------------------
-- Tank stat model (same formulas as the web guide)
-- Level 60 Warrior vs level 63 boss (skill 315). WFB talents 5/15/31: Deflection +5% parry,
-- Anticipation +10 defense, Shield Specialization +5% block. Human base stats, unbuffed.
-- ---------------------------------------------------------------------------
PR.MODEL = { baseAgi = 80, baseSta = 110, baseHP = 1689, anticip = 10, deflect = 5, shieldSpec = 5,
  bossSkill = 315, bossLvl = 63, defCap = 440, hitCap = 8, expCap = 6.5, crushCap = 102.4 }
PR.useEnchants = true
-- Protection Paladin: level 60 vs boss 63. Build (WoW Forever BiS List): Anticipation 3 (+12 Def), Deflection 5, Toughness 2,
-- Precision 3 (+3% hit: gear needs 5%), Divine Strength 5 (+10% Strength). Human base stats.
PR.PMODEL = { baseAgi = 65, baseSta = 100, baseHP = 1381, bossSkill = 315, bossLvl = 63, defCap = 440, hitCap = 8, expCap = 6.5, crushCap = 102.4 }
-- per-spec tank data: model, weights, set bonuses (one tracked set), talents (a = Anticipation ranks, d = parry %, s = block %,
-- t = armor % from items, h = hit %), weapon DPS weight
-- base stats per class for the generated specs (health, crit from agility / intellect)
PR.XBASE = { WARRIOR = { baseStr = 120, baseAgi = 80, baseSta = 110, baseHP = 1689, agiCrit = 20, baseInt = 30, baseCrit = 0, intPerCrit = 60 },
  DRUID = { baseStr = 65, baseAgi = 65, baseSta = 70, baseHP = 1483, agiCrit = 20, baseInt = 110, baseCrit = 1.8, intPerCrit = 60 },
  HUNTER = { baseStr = 60, baseAgi = 130, baseSta = 85, baseHP = 1467, agiCrit = 53, baseInt = 75, baseCrit = 0, intPerCrit = 60 },
  PRIEST = { baseStr = 40, baseAgi = 45, baseSta = 55, baseHP = 1397, agiCrit = 20, baseInt = 130, baseCrit = 0.8, intPerCrit = 59.5 },
  ROGUE = { baseStr = 85, baseAgi = 130, baseSta = 75, baseHP = 1523, agiCrit = 29, baseInt = 35, baseCrit = 0, intPerCrit = 60 },
  SHAMAN = { baseStr = 85, baseAgi = 50, baseSta = 95, baseHP = 1423, agiCrit = 20, baseInt = 105, baseCrit = 2.2, intPerCrit = 59.5 } }
-- in BiS the tracked set is the spec's Raid P1 tier set (bonus stats + WFB's proc EP), cached per spec
local phaseCache = {}
function PR.PhaseSets(kind, spec, t)
  if not PR.BIS() or not t then return t end
  local key = kind .. spec
  local c = phaseCache[key]
  if c and c.base == t then return c.t end
  local r = PR.RAID_SETS and PR.RAID_SETS[spec]
  local n = {}
  for a, b in pairs(t) do n[a] = b end
  n.track = r and r.n or nil; n.sets = r and { [r.n] = r.b } or {}
  phaseCache[key] = { base = t, t = n }
  return n
end
local xTK, xMEL = {}, {}
local baseTK
function PR.TK(spec)
  spec = spec or PR.spec
  return PR.PhaseSets("T", spec, baseTK(spec))
end
baseTK = function(spec)
  spec = spec or PR.spec
  local x = PR.XSPEC and PR.XSPEC[spec]
  if x and x.kind == "tank" then -- Feral bear: no parry, no block
    if not xTK[spec] then
      local B = PR.XBASE[string.upper(x.cls)]
      xTK[spec] = { M = { baseAgi = B.baseAgi, baseSta = B.baseSta, baseHP = B.baseHP, bossSkill = 315, bossLvl = 63, defCap = 440, hitCap = 8, expCap = 6.5,
          crushCap = 102.4, noParry = true, noBlock = true },
        W = x.W, sets = { [x.track] = x.sets }, track = x.track, wdps = 0, strMult = 1,
        tal = function() return { a = 0, d = 0, s = 0, t = 0, h = x.hitTal or 0 } end }
    end
    return xTK[spec]
  end
  if spec == "pprot" then
    return { M = PR.PMODEL, W = PR.EPW_PP, sets = PR.PPROT_SETS, track = "Deathbone Guardian", wdps = 0, strMult = 1.1,
      tal = function(R) return { a = R.panticip or 0, d = R.pdeflect or 0, s = 0, t = (R.ptough or 0) * 2, h = R.pprec or 0 } end }
  end
  return { M = PR.MODEL, W = PR.EPW, sets = PR.PROT_SETS, track = "Battlegear of Heroism", wdps = 1.235, strMult = 1,
    tal = function(R) return { a = R.anticip or 0, d = (R.deflect or 0) * PR.TALENTS.deflect.per, s = (R.shieldSpec or 0) * PR.TALENTS.shieldSpec.per,
      t = (R.tough or 0) * PR.TALENTS.tough.per, h = 0 } end }
end

-- Talents that change tank stats. Names in English and Spanish clients.
-- Each talent is recognised three ways, so it works on any client language and on Forever's tree:
-- 1) localized name, 2) its icon, 3) its classic tree position (tab, tier, column) with 5 max ranks.
PR.TALENTS = {
  anticip = { per = 4, id = 12297, pos = { 3, 2, 1 }, icon = "spell_nature_mirrorimage",                 -- Forever: +4 defense per rank
    names = { "Anticipation", "Anticipación", "Antecipação", "Antizipation", "Anticipazione" } },
  deflect = { per = 1, id = 16462, pos = { 1, 1, 2 }, icon = "ability_parry",                             -- +1% parry per rank
    names = { "Deflection", "Desvío", "Desviación", "Deflexão", "Abwehr", "Déviation", "Deviazione" } },
  shieldSpec = { per = 1, id = 12298, pos = { 3, 1, 2 }, icon = "inv_shield_06",                          -- +1% block per rank
    names = { "Shield Specialization", "Especialización en escudos", "Especialización con escudos",
      "Especialização em Escudo", "Schildspezialisierung", "Spécialisation Bouclier", "Specializzazione in Scudi" } },
  tough = { per = 2, pos = { 0, 0, 0 }, icon = "spell_holy_devotion",                         -- +2% armor; not in the Forever warrior tree
    names = { "Toughness", "Dureza", "Robustez", "Zähigkeit", "Robustesse", "Robustezza" } },
  cruelty = { per = 1, id = 12320, pos = { 2, 1, 3 }, icon = "ability_rogue_eviscerate",                  -- Fury: +1% crit per rank
    names = { "Cruelty", "Crueldad", "Crueldade", "Grausamkeit", "Cruauté", "Crudeltà" } },
  -- Warlock
  sup = { cls = "WARLOCK", per = 1, id = 18174, pos = { 1, 1, 2 }, icon = "spell_shadow_unsummonbuilding",      -- +1% spell hit per rank
    names = { "Suppression", "Supresión", "Supressão", "Unterdrückung", "Soppressione" } },
  prec = { cls = "MAGE", per = 2, pos = { 0, 0, 0 }, icon = "spell_ice_magicdamage",                              -- Mage: +2% spell hit per rank (3)
    names = { "Precision", "Elemental Precision", "Precisión", "Precisión elemental", "Precisão", "Präzision", "Précision" } },
  dev = { cls = "WARLOCK", per = 1, id = 18130, pos = { 3, 3, 3 }, icon = "spell_fire_flameshock",              -- +1% crit (Destruction spells)
    names = { "Devastation", "Devastación", "Devastação", "Verwüstung", "Dévastation", "Devastazione" } },
  -- Paladin (Forever tree: Holy, Protection, Retribution)
  panticip = { cls = "PALADIN", per = 4, id = 105636, pos = { 2, 4, 3 }, icon = "spell_magic_lesserinvisibilty",    -- +4 defense per rank
    names = { "Anticipation", "Anticipación", "Antecipação", "Antizipation", "Anticipazione" } },
  pdeflect = { cls = "PALADIN", per = 1, id = 105707, pos = { 3, 1, 2 }, icon = "ability_parry",                    -- +1% parry per rank
    names = { "Deflection", "Desvío", "Desviación", "Deflexão", "Abwehr", "Déviation", "Deviazione" } },
  ptough = { cls = "PALADIN", per = 2, id = 105630, pos = { 2, 3, 4 }, icon = "spell_holy_devotion",                -- +2% armor from items per rank
    names = { "Toughness", "Dureza", "Robustez", "Zähigkeit", "Robustesse", "Robustezza" } },
  pprec = { cls = "PALADIN", per = 1, id = 105638, pos = { 2, 2, 1 }, icon = "ability_rogue_ambush",                -- +1% hit per rank (3)
    names = { "Precision", "Precisión", "Precisão", "Präzision", "Précision", "Precisione" } },
  conv = { cls = "PALADIN", per = 2, id = 105703, pos = { 3, 2, 2 }, icon = "spell_holy_retributionaura",           -- +2% crit per rank (3)
    names = { "Conviction", "Convicción", "Convicção", "Überzeugung", "Conviction", "Convinzione" } },
}
for _, t in pairs(PR.TALENTS) do t.cls = t.cls or "WARRIOR" end
-- the build talents the plan assumes (Paladin: WoW Forever BiS List builds)
PR.DEFAULT_RANKS = { anticip = 5, deflect = 5, shieldSpec = 5, tough = 0, cruelty = 5, sup = 5, dev = 5, prec = 3,
  panticip = 3, pdeflect = 5, ptough = 2, pprec = 3, conv = 3 }

local iconIdCache = {}
local function iconMatches(tex, wanted)
  if not tex then return false end
  if type(tex) == "string" then return tex:lower():find(wanted, 1, true) ~= nil end
  if GetFileIDFromPath then
    local id = iconIdCache[wanted]
    if id == nil then
      local ok, v = pcall(GetFileIDFromPath, "Interface\\Icons\\" .. wanted)
      id = (ok and v) or false; iconIdCache[wanted] = id
    end
    return id and id == tex or false
  end
  return false
end

-- ---------------------------------------------------------------------------
-- Talent API adapter. Clients expose talents in different shapes:
--   classic   GetTalentInfo(tab, i) -> name, icon, tier, column, rank, maxRank
--   newer     C_SpecializationInfo.GetTalentInfo({ specializationIndex = tab, talentIndex = i }) -> table
-- Every call is pcall'd, so a client with a different signature never throws an error.
-- ---------------------------------------------------------------------------
PR.talentErr = nil
local function noteErr(e) if not PR.talentErr and e then PR.talentErr = tostring(e) end end

local function numTabs()
  if GetNumTalentTabs then
    local ok, n = pcall(GetNumTalentTabs)
    if ok and type(n) == "number" and n > 0 then return n end
    if not ok then noteErr(n) end
  end
  return 3 -- warriors: Arms, Fury, Protection
end

local function fromTable(t)
  if type(t) ~= "table" then return nil end
  local name = t.name or t.talentName
  if not name then return nil end
  return name, t.icon or t.fileID or t.texture, t.tier or t.row, t.column or t.col,
    t.rank or t.currentRank or (t.selected and 1) or 0, t.maxRank or t.maxRanks or 5
end

-- Calls fn(tab, name, icon, tier, column, rank, maxRank) for every talent the client exposes.
--   classic clients: GetTalentInfo(tab, index)
--   WoW Forever:     only C_SpecializationInfo.GetTalentInfo(query), and the query needs tier + column
--                    ("query.tier must be specified"), so we walk the tree grid: tab x tier x column.
PR.talentRaw = nil
local function rawKeys(t)
  local k = {}
  for key, v in pairs(t) do k[#k + 1] = tostring(key) .. "=" .. tostring(v) end
  table.sort(k)
  return table.concat(k, ", ")
end

local function forEachTalentClassic(fn)
  for tab = 1, numTabs() do
    local n = 30
    if GetNumTalents then
      local ok, v = pcall(GetNumTalents, tab)
      if ok and type(v) == "number" and v > 0 then n = v elseif not ok then noteErr(v) end
    end
    for i = 1, n do
      local ok, a, b, c, d, e, f = pcall(GetTalentInfo, tab, i)
      if ok then
        if type(a) == "string" then fn(tab, a, b, c, d, e, f)
        else
          local nm, ic, ti, co, rk, mx = fromTable(a)
          if nm then fn(tab, nm, ic, ti, co, rk, mx) end
        end
      else noteErr(a); break end
    end
  end
end

-- C_SpecializationInfo.GetTalentInfo(query): the query shape differs between clients, so we try
-- several shapes on a few cells and keep the first one that returns a talent. Results can be a
-- table or classic-style multiple values (name, icon, tier, column, rank, maxRank).
local QUERY = {
  { "spec+tier+col+group", function(tab, ti, co) return { specializationIndex = tab, tier = ti, column = co, groupIndex = 1, isInspect = false } end },
  { "spec+tier+col",       function(tab, ti, co) return { specializationIndex = tab, tier = ti, column = co } end },
  { "tier+col (no spec)",  function(tab, ti, co) return { tier = ti, column = co, groupIndex = 1, isInspect = false, target = "player" } end },
  { "0-based spec/tier/col", function(tab, ti, co) return { specializationIndex = tab - 1, tier = ti - 1, column = co - 1 } end },
  { "spec 1-based, tier/col 0-based", function(tab, ti, co) return { specializationIndex = tab, tier = ti - 1, column = co - 1 } end },
  { "spec 0-based, tier/col 1-based", function(tab, ti, co) return { specializationIndex = tab - 1, tier = ti, column = co } end },
  { "talentIndex", function(tab, ti, co) return { specializationIndex = tab, talentIndex = (ti - 1) * 4 + co, tier = ti, column = co } end },
}
PR.talentProbe = nil
PR.talentQuery = nil -- index into QUERY once one works

local function callCS(q)
  local r = { pcall(C_SpecializationInfo.GetTalentInfo, q) }
  if not r[1] then return false, r[2] end
  local a = r[2]
  if type(a) == "table" then
    if not PR.talentRaw then PR.talentRaw = rawKeys(a) end
    return true, fromTable(a)
  elseif type(a) == "string" then
    if not PR.talentRaw then
      local parts = {}
      for k = 2, math.min(#r, 10) do parts[#parts + 1] = tostring(r[k]) end
      PR.talentRaw = "multi: " .. table.concat(parts, ", ")
    end
    return true, a, r[3], r[4], r[5], r[6], r[7]
  end
  return true, nil, type(a)
end

local function pickQuery()
  if PR.talentQuery then return PR.talentQuery end
  local report = {}
  for qi, Q in ipairs(QUERY) do
    local nils, errs, firstErr, retType = 0, 0, nil, nil
    for tab = 1, 3 do for ti = 1, 3 do for co = 1, 4 do
      local ok, nm, ic = callCS(Q[2](tab, ti, co))
      if not ok then errs = errs + 1; firstErr = firstErr or nm
      elseif nm then
        report[#report + 1] = Q[1] .. ": OK"
        PR.talentProbe = table.concat(report, " | ")
        PR.talentQuery = qi
        return qi
      else nils = nils + 1; retType = retType or ic end
    end end end
    report[#report + 1] = string.format("%s: %d %s, %d err%s", Q[1], nils, tostring(retType or "nil"), errs,
      firstErr and (" (" .. tostring(firstErr):sub(1, 60) .. ")") or "")
  end
  PR.talentProbe = table.concat(report, " | ")
  return nil
end


-- WoW Forever stores talents in the trait system (C_ClassTalents / C_Traits), like retail.
-- Walk every node of the active config; the talent is identified by its spell ID (and name).
local function spellName(id)
  if not id then return nil end
  if C_Spell and C_Spell.GetSpellName then local ok, n = pcall(C_Spell.GetSpellName, id); if ok and n then return n end end
  if C_Spell and C_Spell.GetSpellInfo then local ok, i = pcall(C_Spell.GetSpellInfo, id); if ok and type(i) == "table" then return i.name end end
  if GetSpellInfo then local ok, n = pcall(GetSpellInfo, id); if ok then return n end end
end

PR.talentTraits = nil -- diagnostics: "config N, trees T, nodes X, bought Y"
local function forEachTrait(fn)
  if not (C_Traits and C_Traits.GetConfigInfo and C_Traits.GetTreeNodes and C_Traits.GetNodeInfo
          and C_ClassTalents and C_ClassTalents.GetActiveConfigID) then return false end
  local okA, configID = pcall(C_ClassTalents.GetActiveConfigID)
  if not okA then noteErr(configID); return false end
  if not configID then PR.talentTraits = "no active config"; return false end
  local okC, cfg = pcall(C_Traits.GetConfigInfo, configID)
  if not okC then noteErr(cfg); return false end
  if type(cfg) ~= "table" or type(cfg.treeIDs) ~= "table" then PR.talentTraits = "config " .. tostring(configID) .. " has no trees"; return false end
  local nodes, bought, any = 0, 0, false
  for _, treeID in ipairs(cfg.treeIDs) do
    local okN, list = pcall(C_Traits.GetTreeNodes, treeID)
    for _, nodeID in ipairs(okN and type(list) == "table" and list or {}) do
      local okI, node = pcall(C_Traits.GetNodeInfo, configID, nodeID)
      if okI and type(node) == "table" then
        nodes = nodes + 1
        local rank = node.ranksPurchased or node.activeRank or node.currentRank or 0
        local maxRank = node.maxRanks or 5
        local entryID = (node.activeEntry and node.activeEntry.entryID) or (node.entryIDs and node.entryIDs[1])
        local spellID, name, icon
        if entryID and C_Traits.GetEntryInfo and C_Traits.GetDefinitionInfo then
          local okE, entry = pcall(C_Traits.GetEntryInfo, configID, entryID)
          if okE and type(entry) == "table" and entry.definitionID then
            local okD, def = pcall(C_Traits.GetDefinitionInfo, entry.definitionID)
            if okD and type(def) == "table" then
              spellID = def.spellID
              name = (def.overrideName and def.overrideName ~= "") and def.overrideName or spellName(spellID)
              icon = def.overrideIcon
            end
          end
        end
        if rank > 0 then bought = bought + 1 end
        if name or spellID then
          any = true
          if not PR.talentRaw and rank > 0 then PR.talentRaw = rawKeys(node):sub(1, 200) end
          fn(nil, name or ("spell " .. tostring(spellID)), icon, nil, nil, rank, maxRank, spellID)
        end
      end
    end
  end
  PR.talentTraits = string.format("config %s, trees %d, nodes %d, bought %d", tostring(configID), #cfg.treeIDs, nodes, bought)
  return any
end

local function forEachTalent(fn)
  if GetTalentInfo then return forEachTalentClassic(fn) end
  if forEachTrait(fn) then return end
  local CS = C_SpecializationInfo
  if not (CS and CS.GetTalentInfo) then return end
  local qi = pickQuery()
  if not qi then return end
  local build, seen = QUERY[qi][2], {}
  for tab = 1, numTabs() do
    for tier = 1, 9 do
      for col = 1, 4 do
        local ok, nm, ic, ti, co, rk, mx = callCS(build(tab, tier, col))
        if not ok then noteErr(nm)
        elseif nm then
          local key = nm .. "|" .. tostring(ti or tier) .. "|" .. tostring(co or col)
          if not seen[key] then
            seen[key] = true
            fn(tab, nm, ic, tier, col, rk, mx)
          end
        end
      end
    end
  end
end

local function tabName(tab)
  if GetTalentTabInfo then
    local vals = { pcall(GetTalentTabInfo, tab) }
    if vals[1] then
      for k = 2, #vals do
        local v = vals[k]
        if type(v) == "string" and #v < 32 and not v:find("\\") and not v:find("^Warrior") and not v:find("^Warlock") and not v:find("^Paladin") then return v end
        if type(v) == "table" and v.name then return v.name end
      end
    end
  end
  return ({ "Arms", "Fury", "Protection" })[tab] or ("tab " .. tab)
end

-- Returns ranks (or nil if the talent API has no data yet) and how each talent was matched.
function PR.ReadTalents()
  local ranks, how, any = {}, {}, false
  local byName, byIcon, byPos = {}, {}, {}
  local byId = {}
  forEachTalent(function(tab, name, tex, tier, col, rank, maxRank, spellID)
    any = true
    rank = tonumber(rank) or 0
    local _, cls = UnitClass("player")
    local myCls = PR.CLASS_SPECS[cls] and cls or "WARRIOR"
    for key, t in pairs(PR.TALENTS) do
      if t.cls == myCls then -- only this class's talents
        if spellID and t.id and spellID == t.id then byId[key] = rank end
        for _, nm in ipairs(t.names) do if name == nm then byName[key] = rank end end
        if iconMatches(tex, t.icon) then byIcon[key] = rank end
        if tab == t.pos[1] and tier == t.pos[2] and col == t.pos[3] and (tonumber(maxRank) or 5) == 5 then byPos[key] = rank end
      end
    end
  end)
  if not any then return nil end -- talent data not loaded yet (or no usable API)
  for key in pairs(PR.TALENTS) do
    if byId[key] then ranks[key], how[key] = byId[key], "id"
    elseif byName[key] then ranks[key], how[key] = byName[key], "name"
    elseif byIcon[key] then ranks[key], how[key] = byIcon[key], "icon"
    elseif byPos[key] then ranks[key], how[key] = byPos[key], "pos"
    else ranks[key], how[key] = 0, "none" end
  end
  PR.talentHow = how
  return ranks
end

-- /difu talents: what the client reports, to check what the addon is reading (never throws)
function PR.DumpTalents()
  local P = "|cffc69b6dDifu'sBisProRoute|r "
  PR.talentErr = nil
  local api = {}
  for _, n in ipairs({ "GetNumTalentTabs", "GetTalentTabInfo", "GetNumTalents", "GetTalentInfo" }) do
    api[#api + 1] = n .. "=" .. (_G[n] and "yes" or "no")
  end
  api[#api + 1] = "C_SpecializationInfo.GetTalentInfo=" .. ((C_SpecializationInfo and C_SpecializationInfo.GetTalentInfo) and "yes" or "no")
  print(P .. "API: " .. table.concat(api, ", "))
  local shown, total, lastTab = 0, 0, nil
  PR.talentRaw, PR.talentQuery, PR.talentProbe, PR.talentTraits = nil, nil, nil, nil
  forEachTalent(function(tab, name, tex, tier, col, rank, maxRank, spellID)
    total = total + 1
    if (tonumber(rank) or 0) > 0 then
      if tab and tab ~= lastTab then print(P .. "|cffffd100" .. tostring(tabName(tab)) .. "|r"); lastTab = tab end
      shown = shown + 1
      if spellID then
        print(string.format("  %s %s/%s  (spell %s)", tostring(name), tostring(rank), tostring(maxRank), tostring(spellID)))
      else
        print(string.format("  %s %s/%s  (tier %s, col %s, icon %s)", tostring(name), tostring(rank), tostring(maxRank), tostring(tier), tostring(col), tostring(tex)))
      end
    end
  end)
  print(P .. string.format("%d talentos leídos, %d con puntos / %d talents read, %d with points", total, shown, total, shown))
  if total == 0 then -- only when nothing was read: full diagnostics
    if PR.talentRaw then print(P .. "raw: " .. PR.talentRaw:sub(1, 240)) end
    if PR.talentTraits then print(P .. "traits: " .. PR.talentTraits) end
    if PR.talentProbe then print(P .. "probe: " .. PR.talentProbe:sub(1, 400)) end
    if C_SpecializationInfo then
      local ks = {}
      for k in pairs(C_SpecializationInfo) do ks[#ks + 1] = tostring(k) end
      table.sort(ks)
      print(P .. "C_SpecializationInfo: " .. table.concat(ks, ", "):sub(1, 400))
    end
    local other = {}
    for _, n in ipairs({ "C_ClassTalents", "C_Traits", "C_Talent", "GetSpecialization", "GetNumSpecializations", "GetActiveTalentGroup", "GetTalentTreeRoles", "IsPlayerSpell" }) do
      other[#other + 1] = n .. "=" .. (_G[n] and "yes" or "no")
    end
    print(P .. table.concat(other, ", "))
  else
    if PR.talentTraits then print(P .. "traits: " .. PR.talentTraits) end
  end
  if PR.talentErr then print(P .. "|cffff5555API error:|r " .. PR.talentErr) end
  PR.liveRanks = PR.ReadTalents()
  local R, live = PR.LiveRanks()
  local how = PR.talentHow or {}
  if PR.IsPal() then
    print(P .. (live and "OK" or "DEFAULT") .. string.format(": Anticipation %d (%s) · Deflection %d (%s) · Toughness %d (%s) · Precision %d (%s) · Conviction %d (%s)",
      R.panticip or 0, how.panticip or "-", R.pdeflect or 0, how.pdeflect or "-", R.ptough or 0, how.ptough or "-",
      R.pprec or 0, how.pprec or "-", R.conv or 0, how.conv or "-"))
    return
  end
  if PR.IsMage() then
    print(P .. (live and "OK" or "DEFAULT") .. string.format(": Precision %d (%s)", R.prec or 0, how.prec or "-"))
    return
  end
  if PR.IsWL() then
    print(P .. (live and "OK" or "DEFAULT") .. string.format(": Suppression %d (%s) · Devastation %d (%s)",
      R.sup or 0, how.sup or "-", R.dev or 0, how.dev or "-"))
    return
  end
  print(P .. (live and "OK" or "DEFAULT") .. string.format(": Anticipation %d (%s) · Deflection %d (%s) · Shield Spec %d (%s) · Cruelty %d (%s)",
    R.anticip or 0, how.anticip or "-", R.deflect or 0, how.deflect or "-", R.shieldSpec or 0, how.shieldSpec or "-",
    R.cruelty or 0, how.cruelty or "-"))
end

-- plan a given class (its last used spec)
function PR.SetClass(cls)
  if not PR.CLASS_SPECS[cls] or PR.SpecClass(PR.spec) == cls then return false end
  local last = PR.char and PR.char.lastSpec and PR.char.lastSpec[cls]
  PR.ApplySpec(last or PR.CLASS_SPECS[cls][1])
  return true
end
-- switch the planner to the next supported class (its last used spec)
function PR.ToggleClass()
  local cur, cls = PR.SpecClass(PR.spec), "WARRIOR"
  for i, c in ipairs(PR.CLASS_ORDER) do if c == cur then cls = PR.CLASS_ORDER[i % #PR.CLASS_ORDER + 1] end end
  local last = PR.char and PR.char.lastSpec and PR.char.lastSpec[cls]
  PR.ApplySpec(last or PR.CLASS_SPECS[cls][1])
end
-- the talents read from the client (or the build's when they cannot be read): used by the Optimize tab
function PR.LiveRanks()
  if PR.liveRanks and not PR.OtherClass() then return PR.liveRanks, true end
  return PR.DEFAULT_RANKS, false
end
-- the plan (presets, Plan stats, caps) always assumes the build's talents, so a preset never changes with
-- your current talents; missing talents are shown in red on the stats sheet
function PR.Ranks() return PR.DEFAULT_RANKS, false end
-- required rank of each talent shown on the stats sheet, per class/spec
function PR.ReqTalents()
  if PR.spec == "pprot" then return { { "panticip", "Anticipation", 3 }, { "pdeflect", "Deflection", 5 }, { "ptough", "Toughness", 2 }, { "pprec", "Precision", 3 } } end
  if PR.spec == "ret" then return { { "pprec", "Precision", 3 }, { "conv", "Conviction", 3 } } end
  if PR.spec == "holy" or PR.XS() then return {} end
  if PR.IsMage() then return { { "prec", "Precision", 3 } } end
  if PR.IsWL() then
    local t = { { "sup", "Suppression", PR.spec == "demo" and 1 or 5 } }
    if PR.spec == "destro" then t[2] = { "dev", "Devastation", 5 } end
    return t
  end
  if PR.IsFury() then return { { "cruelty", "Cruelty", 5 } } end
  return { { "anticip", "Anticipation", 5 }, { "deflect", "Deflection", 5 }, { "shieldSpec", "Shield Spec", 5 } }
end

function PR.BaseStats()
  if PR.OtherClass() then local M = PR.TK().M; return M.baseAgi, M.baseSta end -- planning another class: its model
  if PR.baseCache then return PR.baseCache[1], PR.baseCache[2] end
  local agi, sta = PR.TK().M.baseAgi, PR.TK().M.baseSta
  if UnitStat then
    local okA, bA = pcall(UnitStat, "player", 2)
    local okS, bS = pcall(UnitStat, "player", 3)
    if okA and bA and bA > 0 then agi = bA end
    if okS and bS and bS > 0 then sta = bS end
  end
  PR.baseCache = { agi, sta }
  return agi, sta
end

-- what the game reports right now (gear + talents + buffs)
function PR.Live()
  local L = {}
  if PR.OtherClass() then return L end -- planning another class: no "Now" column
  local function try(f, ...) if f then local ok, a, b = pcall(f, ...); if ok then return a, b end end end
  L.hp = try(UnitHealthMax, "player")
  local _, eff = try(UnitArmor, "player"); L.armor = eff
  L.dodge = try(GetDodgeChance); L.parry = try(GetParryChance); L.block = try(GetBlockChance)
  local base, mod = try(UnitDefense, "player"); if base then L.D = base + (mod or 0) end
  L.hit = try(GetHitModifier)
  local _, st = try(UnitStat, "player", 3); L.sta = st
  local _, sr = try(UnitStat, "player", 1); L.str = sr
  local _, ag = try(UnitStat, "player", 2); L.agi = ag
  if UnitAttackPower then
    local ok, base, pos, neg = pcall(UnitAttackPower, "player")
    if ok and base then L.ap = base + (pos or 0) + (neg or 0) end
  end
  L.crit = try(GetCritChance)
  if GetExpertise then local e = try(GetExpertise); if e then L.exp = e end end
  if PR.IsWL() then
    L.hit = try(GetSpellHitModifier); L.crit = try(GetSpellCritChance, 6)
    L.shadow = try(GetSpellBonusDamage, 6); L.fire = try(GetSpellBonusDamage, 3)
    L.frost = try(GetSpellBonusDamage, 5); L.arcane = try(GetSpellBonusDamage, 7)
    if L.shadow and L.fire then L.sp = math.min(L.shadow, L.fire, L.frost or L.fire, L.arcane or L.fire) end
    L.nature = try(GetSpellBonusDamage, 4)
    local sch = ({ aff = "shadow", demo = "fire", destro = "fire", arcane = "arcane", fire = "fire", frost = "frost" })[PR.spec]
    local C = PR.CASTER[PR.spec]
    if PR.XS() and C then sch = ({ arp = "arcane", shp = "shadow", nap = "nature", fip = "fire" })[C.school] end
    L.school = sch and L[sch]
    if PR.IsHeal() then L.heal = try(GetSpellBonusHealing); L.school = L.heal; L.crit = try(GetSpellCritChance, 2); L.hit = nil end
    local _, it = try(UnitStat, "player", 4); L.int = it
    local _, sp = try(UnitStat, "player", 5); L.spi = sp
  end
  return L
end

-- WoW Forever BiS List tank weights (EP). Defense and hit are constraints (440 / 8%), not weights.
PR.EPW = { sta = 1, str = 0.539, agi = 0.574, armor = 0.052, ap = 0.235, crit = 5.235, dodge = 3.026, parry = 3.391, bv = 0.661, blk = 0.087, exp = 19.3, def = 0.17 } -- WFB tank weights, 21 Nov 2026
-- WoW Forever BiS List Protection Paladin weights; def 1.22 = the avoidance one Defense point gives above the cap.
PR.EPW_PP = { sta = 1, str = 0.025, armor = 0.045, bv = 0.484, sp = 0.031, hop = 0.031, int = 0.2, agi = 0.568, crit = 0.296, haste = 2.25,
  blk = 5.167, dodge = 8.537, parry = 8.302, def = 1.22 }
-- set bonuses with stats: Deathbone 2 = +3 Defense, Krol'dok 2 = +100 armor / 3 = +5 Defense, Soulforge 3 = +8 MP5 / 6 = +23 spell power
PR.PPROT_SETS = { ["Deathbone Guardian"] = { { need = 2, st = { def = 3 } } },
  ["Krol'dok Battlegear"] = { { need = 2, st = { armor = 100 } }, { need = 3, st = { def = 5 } } },
  ["Soulforge Armor"] = { { need = 3, st = { mp5 = 8 } }, { need = 6, st = { sp = 23, heal = 23 } } } }
local epCache = setmetatable({}, { __mode = "k" })
local epRaw
function PR.EP(o, slotK)
  local e = epRaw(o, slotK)
  if o.thr then e = e + o.thr * PR.THR_EP * ((PR.TK().W and PR.TK().W.ap) or 0) end
  return e
end
epRaw = function(o, slotK)
  if not o then return 0 end
  local c = epCache[o]
  if c and c[slotK] then return c[slotK] end
  local e = PR.EPRaw(o, slotK)
  if not c then c = {}; epCache[o] = c end
  c[slotK] = e
  return e
end
-- Fury: WoW Forever BiS List weights (WoWSims preset "Pre-BiS - Fury"); hit 16.9 EP/% up to 8% then 4.21 to 27%,
-- expertise 23.5 EP/% up to 6.5%. Item EP counts hit at 4.21; the extra value under the cap is added in CalcFury.
PR.FMODEL = { baseStr = 120, baseAgi = 80, baseSta = 110, baseHP = 1689, hitCap = 8, whiteCap = 27, expCap = 6.5 }
PR.EPW_F = { str = 2.2, agi = 1.7, ap = 1, crit = 31.64, sta = 0.1, exp = 23.5, hit = 4.21 }
-- Retribution Paladin (two-hander): build Precision 3 (+3% hit), Conviction 3 (+6% crit), Divine Strength 5, Divine Intellect 5. Human base stats.
PR.RMODEL = { baseStr = 105, baseAgi = 65, baseSta = 100, baseHP = 1381, hitCap = 8, whiteCap = 8, expCap = 6.5 }
-- WFB Retribution weights; hit (68.3 EP per 1% up to the cap) and expertise (51) are the values WFB's item EP implies.
-- Two-hander: 13.85 EP per weapon DPS + 158.5 per 1.0 speed over 3.3.
PR.EPW_R = { str = 2.4, agi = 2.23, ap = 1, crit = 43.12, int = 2.06, sta = 0.1, sp = 2.36, hop = 2.36, mp5 = 0.23, haste = 18.1, pen = 0.01, exp = 51 }
-- per-spec melee data: weapon weights, hit EP up to the cap, hit / crit from talents, tracked set
local baseMEL
-- BiS phase: WoWSims Forever's own BiS EP weights for the specs it has a raid BiS set for (Fury, Rogues, Retribution)
local wsMelCache = {}
local function wsMEL(spec, m)
  local w = PR.BIS() and PR.WS_BIS and PR.WS_BIS[spec]
  if not w or not m then return m end
  local c = wsMelCache[spec]
  if c and c.src == m then return c.v end
  local v, W = {}, {}
  for a, b in pairs(m) do v[a] = b end
  for a, b in pairs(m.W or {}) do W[a] = b end
  for a, b in pairs(w) do if a ~= "mhdps" and a ~= "ohdps" then W[a] = b end end
  v.W = W; v.hitEP = math.max(m.hitEP or 0, w.hit or 0)
  if (m.mh or 0) ~= 0 then v.mh = w.mhdps or m.mh end
  if (m.oh or 0) ~= 0 then v.oh = w.ohdps or m.oh end
  wsMelCache[spec] = { src = m, v = v }
  return v
end
function PR.MEL(spec)
  spec = spec or PR.spec
  return wsMEL(spec, PR.PhaseSets("M", spec, baseMEL(spec)))
end
baseMEL = function(spec)
  local x = PR.XSPEC and PR.XSPEC[spec]
  if x and x.kind == "melee" then
    if not xMEL[spec] then
      local B = PR.XBASE[string.upper(x.cls)]
      local W = {}; for k, v in pairs(x.W) do W[k] = v end; W.hit = x.Whit; W.exp = x.expW
      xMEL[spec] = { M = { baseStr = B.baseStr, baseAgi = B.baseAgi, baseSta = B.baseSta, baseHP = B.baseHP, hitCap = 8, whiteCap = x.dw and 27 or 8,
          expCap = 6.5, agiCrit = B.agiCrit }, W = W, mh = 0, spd = 0, spd0 = 0, oh = 0, hitEP = x.hitEP, strMult = 1, track = x.track,
        sets = { [x.track] = x.sets }, hitTal = function() return x.hitTal or 0 end, critTal = function() return x.critTal or 0 end }
    end
    return xMEL[spec]
  end
  if spec == "ret" then
    return { M = PR.RMODEL, W = PR.EPW_R, mh = 13.85, spd = 158.5, spd0 = 3.3, oh = 0, hitEP = 68.3, strMult = 1.1, track = "Soulforge Armor",
      sets = { ["Soulforge Armor"] = { { need = 3, st = { mp5 = 8 } }, { need = 4, pe = 23.5 }, { need = 6, st = { sp = 23, heal = 23 } } } },
      hitTal = function(R) return R.pprec or 0 end, critTal = function(R) return (R.conv or 0) * 2 end }
  end
  return { M = PR.FMODEL, W = PR.EPW_F, mh = 12.59, spd = 23.9, spd0 = 0, oh = 2.66, hitEP = 16.9, strMult = 1, track = nil, sets = {},
    hitTal = function() return 0 end, critTal = function(R) return (R.cruelty or 0) * PR.TALENTS.cruelty.per end }
end
function PR.EPFury(o, slotK, spec)
  local ML = PR.MEL(spec or o.spec)
  local e, st = 0, o.st or {}
  for k, w in pairs(ML.W) do e = e + (st[k] or 0) * w end
  if o.dps then
    if slotK == "mainhand" then e = e + o.dps * ML.mh + ((o.spd or 0) - ML.spd0) * ML.spd
    elseif slotK == "offhand" then e = e + o.dps * ML.oh
    else e = e + o.dps end
  end
  return e + (o.pe or 0)
end
function PR.EPRaw(o, slotK)
  if PR.MELEE_SPECS[o.spec] then return PR.EPFury(o, slotK, o.spec) end
  if PR.WL_SPECS[o.spec] then return PR.EPWL(o, o.spec) end
  local TK = PR.TK(o.spec)
  local e, st = 0, o.st or {}
  for k, w in pairs(TK.W) do e = e + (st[k] or 0) * w end
  if o.dps then e = e + o.dps * (slotK == "ranged" and (TK.wdps > 0 and 1 or 0) or TK.wdps) end
  return e + (o.pe or 0) -- procs: WFB's own estimated EP (Ironfoe, Flurry Axe...)
end

-- Warlock: level 60 vs level 63 boss. Spell hit cap 17% (Method / Icy Veins); Suppression gives up to 5%.
-- Spell crit = 1.7% + Intellect / 60.6 + gear (+ Devastation for Destruction). WFB weights per spec.
-- WFB gives hit no weight: up to the cap 1% hit counts as max(14, 1.4 x 1% crit), an estimate.
PR.WMODEL = { hitCap = 17, baseInt = 125, baseSta = 80, baseCrit = 1.7, intPerCrit = 60.6, dk = 60 }
PR.CLASS_MODEL = { WARLOCK = { baseInt = 125, baseSta = 80, baseCrit = 1.7, intPerCrit = 60.6 },
  MAGE = { baseInt = 125, baseSta = 75, baseCrit = 0.2, intPerCrit = 59.5 }, PALADIN = { baseInt = 75, baseSta = 100, baseCrit = 3.3, intPerCrit = 54 } }
-- per spec: the main school and the crit from talents the WFB builds use (assumed, not read)
PR.CASTER = { aff = { school = "shp" }, demo = { school = "fip" }, destro = { school = "fip" },
  arcane = { school = "arp", critTal = 9, critNote = "Arcane Instability 3 + Arcane Impact 3", intMult = 1.1 },
  fire = { school = "fip", critTal = 6, critNote = "Critical Mass 3" }, frost = { school = "frp", critTal = 0 },
  holy = { school = "heal", critTal = 0, healer = true, set = "Soulforge Armor" } } -- Holy Paladin: a healer, no hit cap
-- WoW Forever BiS List hit value (EP per 1% up to 17%), from each spec's page
PR.HIT_EP = { aff = 6.94, demo = 10.81, destro = 11.59, arcane = 16.39, fire = 14.49, frost = 16.69, holy = 0 }
-- Sorcerer's Regalia (Mage T0.5): 3 pieces = +8 MP5, 6 = +23 spell power
PR.CASTER_SETS = { ["Sorcerer's Regalia"] = { { need = 3, st = { mp5 = 8 } }, { need = 6, st = { sp = 23 } } },
  ["Soulforge Armor"] = { { need = 3, st = { mp5 = 8 } }, { need = 6, st = { sp = 23, heal = 23 } } } }
-- generated specs use their own set table (classes share a T0.5 set but each spec values it differently)
local function casterSets()
  if PR.BIS() then local r = PR.RAID_SETS and PR.RAID_SETS[PR.spec]; return r and { [r.n] = r.b } or {} end
  local x = PR.XS(); if x then return { [x.track] = x.sets } end return PR.CASTER_SETS end
function PR.CaSet()
  if PR.BIS() then local r = PR.RAID_SETS and PR.RAID_SETS[PR.spec]; return r and r.n or nil end
  return (PR.CASTER[PR.spec] or {}).set or (PR.IsMage() and "Sorcerer's Regalia") or nil
end
function PR.CasterSetBonus(cnt)
  local st = {}
  for name, list in pairs(casterSets()) do
    for _, b in ipairs(list) do
      if (cnt[name] or 0) >= b.need then for k, v in pairs(b.st or {}) do st[k] = (st[k] or 0) + v end end
    end
  end
  return st
end
-- set bonus effects valued by WFB (EP), for the generated specs' T0.5 sets
function PR.CasterSetPE(cnt)
  local e = 0
  for name, list in pairs(casterSets()) do
    for _, b in ipairs(list) do if (cnt[name] or 0) >= b.need then e = e + (b.pe or 0) end end
  end
  return e
end
PR.EPW_WL = {
  aff = { sp = 1, shp = 1, fip = 0, int = 0.36, spi = 0.06, crit = 10.109, mp5 = 0.31, pen = 0.28, haste = 3.16 },
  demo = { sp = 1, shp = 0.26, fip = 0.74, int = 0.33, spi = 0.17, crit = 7.79, mp5 = 0.31, pen = 1.37, haste = 5.39 },
  destro = { sp = 1, shp = 0.35, fip = 0.65, int = 0.4, spi = 0.23, crit = 9.68, mp5 = 0.33, pen = 1, haste = 3.15 },
  arcane = { sp = 1, arp = 0.89, fip = 0.11, int = 0.88, spi = 0.14, sta = 0.1, crit = 10.79, mp5 = 0.18, pen = 1.85, haste = 27.8 },
  fire = { sp = 1, fip = 0.88, arp = 0.12, int = 0.33, sta = 0.1, crit = 11.43, pen = 2.27, haste = 6.81 },
  frost = { sp = 1, frp = 1, int = 0.19, sta = 0.1, spi = 0.01, mp5 = 0.01, crit = 9.38, haste = 11.11 },
  holy = { heal = 1, int = 0.45, spi = 0.15, mp5 = 0.7, crit = 7, sta = 0.1, haste = 5 },
}
function PR.EPWL(o, spec)
  local e, st, W = 0, o.st or {}, PR.EPW_WL[spec] or PR.EPW_WL.destro
  for k, w in pairs(W) do e = e + (st[k] or 0) * w end
  return e + (o.pe or 0)
end
function PR.HitW_WL() return PR.HIT_EP[PR.spec] or 10 end
-- the hit talent of the caster class: Suppression (Warlock, +1%/rank, 5) or Precision (Mage, +2%/rank, 3)
function PR.HitTalent()
  if PR.XS() then return "x", "Build", 1, PR.XS().hitTal or 0 end
  if PR.IsMage() then return "prec", "Precision", 2, 3 end
  return "sup", "Suppression", 1, 5
end
-- returns: spell hit % from talents, Devastation rank, live (read from the client), hit talent rank
-- useLive: the talents read from the client (Optimize tab, export); otherwise the build's (the plan)
function PR.WLRanks(useLive)
  local R, live = PR.LiveRanks()
  if PR.IsHeal() then return 0, 0, live, 0 end
  if PR.XS() then local h = PR.XS().hitTal or 0; return h, 0, live, h end
  if PR.IsMage() then
    local r = (useLive and live) and (R.prec or 0) or 3
    return r * 2, 0, live, r
  end
  if useLive and live then return R.sup or 0, R.dev or 0, true, R.sup or 0 end
  local s = PR.spec == "demo" and 1 or 5
  return s, 5, live, s
end
function PR.WLGearCap(useLive) if PR.IsHeal() then return 0 end local sup = PR.WLRanks(useLive); return math.max(0, PR.WMODEL.hitCap - sup) end
-- a staff in the main hand leaves the off hand empty
function PR.OHBlocked()
  if not PR.IsWL() then return false end
  for _, sl in ipairs(PR.SLOTS) do if sl.k == "mainhand" then local o = PR.Selected(sl); return o and o.two and true or false end end
  return false
end
-- the generated caster / healer specs join the spell model
do
  local SK = { heal = "healL", arp = "arcaneL", shp = "shadowL", nap = "natureL", fip = "fireSpL" }
  for k, x in pairs(PR.XSPEC or {}) do
    if x.kind == "caster" or x.kind == "healer" then
      local sch = x.kind == "healer" and "heal" or ((x.W.arp or 0) > (x.W.nap or 0) and "arp") or (x.W.shp and "shp") or (x.W.nap and "nap") or "fip"
      PR.CASTER[k] = { school = sch, critTal = x.critTal or 0, healer = x.kind == "healer", set = x.track }
      local C = string.upper(x.cls)
      if not PR.CLASS_MODEL[C] then local B = PR.XBASE[C]; PR.CLASS_MODEL[C] = { baseInt = B.baseInt, baseSta = B.baseSta, baseCrit = B.baseCrit, intPerCrit = B.intPerCrit } end
      PR.EPW_WL[k] = x.W; PR.HIT_EP[k] = x.hitEP; PR.CASTER_SETS[x.track] = x.sets
      SCHOOL_L[k] = SK[sch]
    end
  end
end
function PR.CalcWL(overSlot, overOpt)
  local M, W = PR.WMODEL, PR.EPW_WL[PR.spec] or PR.EPW_WL.destro
  local g = { sp = 0, shp = 0, fip = 0, frp = 0, arp = 0, nap = 0, heal = 0, int = 0, sta = 0, spi = 0, hit = 0, crit = 0, mp5 = 0, haste = 0, pen = 0, armor = 0 }
  local ep, mh, cnt = 0, nil, {}
  for _, sl in ipairs(PR.SLOTS) do
    if sl.k == "mainhand" then mh = (overSlot == "mainhand" and overOpt) or PR.Selected(sl) end
  end
  for _, sl in ipairs(PR.SLOTS) do
    local skip = (PR.char.off[sl.k] and overSlot ~= sl.k) or (sl.k == "offhand" and mh and mh.two)
    if not skip then
      local o = (overSlot == sl.k and overOpt) or PR.Selected(sl)
      if o then ep = ep + PR.EP(o, sl.k); if o.set then cnt[o.set] = (cnt[o.set] or 0) + 1 end end
      local ench = PR.useEnchants and sl.ench and sl.ench.st and not (sl.k == "mainhand" and not (o and o.two))
      for k in pairs(g) do
        g[k] = g[k] + ((o and o.st and o.st[k]) or 0)
        if ench then local v = sl.ench.st[k] or 0; g[k] = g[k] + v; ep = ep + v * (W[k] or 0) end
      end
    end
  end
  for k, v in pairs(PR.CasterSetBonus(cnt)) do g[k] = (g[k] or 0) + v; ep = ep + v * (W[k] or 0) end
  ep = ep + PR.CasterSetPE(cnt)
  local sup, dev = PR.WLRanks()
  ep = ep + math.min(g.hit, PR.WLGearCap()) * PR.HitW_WL()
  local C = PR.CASTER[PR.spec] or PR.CASTER.destro
  local CM = PR.CLASS_MODEL[PR.SpecClass(PR.spec)] or PR.CLASS_MODEL.WARLOCK
  local int = math.floor((CM.baseInt + g.int) * (C.intMult or 1) + 0.5)
  local sp = g.sp + (PR.spec == "demo" and M.dk or 0)
  return { wl = true, hit = g.hit + sup, ghit = g.hit, sp = sp, shadow = sp + g.shp, fire = sp + g.fip, frost = sp + g.frp, arcane = sp + g.arp,
    heal = g.heal, school = C.healer and g.heal or sp + (g[C.school] or 0), int = int, sta = CM.baseSta + g.sta, spi = g.spi,
    crit = CM.baseCrit + int / CM.intPerCrit + g.crit + (PR.spec == "destro" and dev or 0) + (C.critTal or 0),
    mp5 = g.mp5, pen = g.pen, haste = g.haste, armor = g.armor, ep = ep }
end

function PR.CalcFury(overSlot, overOpt)
  local ML = PR.MEL()
  local M, W = ML.M, ML.W
  local g = { hit = 0, sta = 0, str = 0, agi = 0, armor = 0, exp = 0, ap = 0, crit = 0, int = 0, sp = 0, mp5 = 0, hop = 0, heal = 0, haste = 0, spi = 0 }
  local ep, mh, oh, sets = 0, 0, 0, {}
  for _, sl in ipairs(PR.SLOTS) do
    if not PR.char.off[sl.k] or overSlot == sl.k then
      local o = (overSlot == sl.k and overOpt) or PR.Selected(sl)
      if o then
        ep = ep + PR.EP(o, sl.k)
        if o.set then sets[o.set] = (sets[o.set] or 0) + 1 end
        if sl.k == "mainhand" and o.dps then mh = o.dps end
        if sl.k == "offhand" and o.dps then oh = o.dps end
      end
      for k in pairs(g) do
        g[k] = g[k] + ((o and o.st and o.st[k]) or 0)
        if PR.useEnchants and sl.ench and sl.ench.st then
          local v = sl.ench.st[k] or 0
          g[k] = g[k] + v
          ep = ep + v * (W[k] or 0)
        end
      end
    end
  end
  if ML.track then -- tracked set (Retribution: Soulforge 3 = +8 MP5, 4 = proc, 6 = +23 spell power)
    for _, b in ipairs(ML.sets[ML.track] or {}) do
      if (sets[ML.track] or 0) >= b.need then
        ep = ep + (b.pe or 0)
        for k, v in pairs(b.st or {}) do g[k] = (g[k] or 0) + v; ep = ep + v * (W[k] or 0) end
      end
    end
  end
  local setOn
  for name, n in pairs(sets) do
    local sb = PR.SET_BONUS and PR.SET_BONUS[name]
    if sb and n >= sb.need then
      setOn = name
      for k, v in pairs(sb.st) do g[k] = (g[k] or 0) + v; ep = ep + v * (W[k] or 0) end
    end
  end
  local R = PR.Ranks()
  local hitTal = ML.hitTal(R)
  local gcap, wHit, wExp = M.hitCap - hitTal, W.hit or 0, W.exp or 0
  ep = ep + math.min(g.hit, gcap) * (ML.hitEP - wHit) - math.max(0, g.hit - (M.whiteCap - hitTal)) * wHit - math.max(0, g.exp - PR.ExpCap()) * wExp
  local fl
  if PR.FlaskOn() then
    local ec = PR.ExpOn() and PR.ExpCap() or 0
    fl = PR.PickFlask(g.hit + hitTal, M.hitCap, g.exp, ec, "ep")
    if fl.st.hit then ep = ep + math.min(2, math.max(0, gcap - g.hit)) * ML.hitEP
    elseif fl.st.exp then ep = ep + math.min(2, math.max(0, PR.ExpCap() - g.exp)) * wExp
    else ep = ep + PR.FlaskEP(fl, "ep") end
    for k, v in pairs(fl.st) do g[k] = (g[k] or 0) + v end
    g.sta = g.sta + 30
  end
  local str, agi, sta = (M.baseStr + g.str) * ML.strMult, M.baseAgi + g.agi, M.baseSta + g.sta
  return { flask = fl, haste = g.haste, fury = true, hit = g.hit + hitTal, ghit = g.hit, exp = g.exp, str = str, agi = agi, sta = sta, ap = 160 + str * 2 + g.ap,
    crit = agi / (M.agiCrit or 20) + g.crit + ML.critTal(R), hp = M.baseHP + 20 + (sta - 20) * 10,
    armor = g.armor + agi * 2, mh = mh, oh = oh, ep = ep, setOn = setOn, sp = g.sp, int = g.int }
end

function PR.Calc(overSlot, overOpt)
  if PR.IsFury() then return PR.CalcFury(overSlot, overOpt) end
  if PR.IsWL() then return PR.CalcWL(overSlot, overOpt) end
  local TK = PR.TK()
  local M = TK.M
  local g = { def = 0, hit = 0, sta = 0, agi = 0, armor = 0, exp = 0, blk = 0, dodge = 0, parry = 0, bv = 0, str = 0, ap = 0, crit = 0, nr = 0, fr = 0 }
  local ep, cnt = 0, {}
  for _, sl in ipairs(PR.SLOTS) do
    if not PR.char.off[sl.k] or overSlot == sl.k then
      local o = (overSlot == sl.k and overOpt) or PR.Selected(sl)
      ep = ep + PR.EP(o, sl.k)
      if o and o.set then cnt[o.set] = (cnt[o.set] or 0) + 1 end
      for k in pairs(g) do
        g[k] = g[k] + ((o and o.st and o.st[k]) or 0)
        if PR.useEnchants and sl.ench and sl.ench.st then g[k] = g[k] + (sl.ench.st[k] or 0) end
      end
    end
  end
  local sbSt, sbPe = PR.ProtSetBonus(cnt)
  for k, v in pairs(sbSt) do g[k] = (g[k] or 0) + v; ep = ep + v * (TK.W[k] or 0) end
  ep = ep + sbPe
  local R = PR.Ranks()
  local tal = TK.tal(R)
  local baseAgi, baseSta = PR.BaseStats()
  local fl
  if PR.FlaskOn() then
    fl = PR.PickFlask(g.hit + tal.h, M.hitCap, g.exp, PR.ExpOn() and PR.ExpCap() or 0, PR.FlaskMode())
    if not fl.st.hit and not fl.st.exp then ep = ep + PR.FlaskEP(fl, "ep") end
    for k, v in pairs(fl.st) do g[k] = (g[k] or 0) + v end
    g.sta = g.sta + 30; ep = ep + 30 * ((TK.W and TK.W.sta) or 0)
  end
  local D = 300 + tal.a * 4 + g.def
  local d = (D - M.bossSkill) * 0.04
  local agi, sta = baseAgi + g.agi, baseSta + g.sta
  local r = { D = D, hit = g.hit + tal.h, ghit = g.hit, exp = g.exp, sta = sta, bv = g.bv }
  r.miss = 5 + d
  r.dodge = agi / 20 + d + g.dodge
  r.parry = M.noParry and 0 or (5 + tal.d + d + g.parry)
  r.block = M.noBlock and 0 or (5 + tal.s + d + g.blk)
  r.crit = math.max(0, 5 - d)
  r.avoid = r.miss + r.dodge + r.parry
  r.full = r.avoid + r.block
  r.armor = g.armor * (1 + tal.t / 100) + agi * 2
  r.dr = math.min(75, r.armor / (r.armor + 400 + 85 * M.bossLvl) * 100)
  r.hp = M.baseHP + 20 + (sta - 20) * 10
  local str = g.str * TK.strMult
  r.str, r.ap, r.critP, r.ep = str, g.ap + str * 2, (M.baseCrit or 0) + agi / (M.agiCrit or 20) + g.crit, ep
  r.nr, r.fr, r.flask = g.nr, g.fr, fl
  return r
end

function PR.Status(id)
  local m = PR.char.steps[id]
  if m == "skipped" then return "skipped" end
  if m == "later" and not (PR.auto and PR.auto[id]) then return "later" end
  if m == "done" or (PR.auto and PR.auto[id]) then return "done" end
  return "pending"
end

-- Step descriptions mention every item a step can unlock: keep only the sentences about items you chose
-- (current spec + selection), like the web guide.
function PR.DescFor(n)
  local text = PR.tx(n.desc) or ""
  local chosen, all = {}, {}
  for _, sl in ipairs(PR.SLOTS) do
    if not PR.char.off[sl.k] then local o = PR.Selected(sl); if o then chosen[o.n] = true end end
  end
  for _, list in pairs(PR.SPEC_SLOTS) do
    for _, sl in ipairs(list) do for _, o in ipairs(sl.opts) do if #o.n > 3 then all[o.n] = true end end end
  end
  local out = {}
  -- split after ". " or "; " only, so decimals like "+1.1%" stay inside their sentence
  for sen in (text:gsub("([%.;])%s+", "%1\n")):gmatch("[^\n]+") do
    local hit, ok = false, false
    for nm in pairs(all) do
      if sen:find(nm, 1, true) then hit = true; if chosen[nm] then ok = true end end
    end
    if not hit or ok then out[#out + 1] = (sen:gsub("^%s+", "")) end
  end
  return table.concat(out, " ")
end

function PR.ComputeRoute()
  local need, items = {}, {}
  local function walk(id, itemId)
    local n = PR.NODE[id]
    if not n then return end
    if not need[id] then need[id] = true; items[id] = {} end
    items[id][itemId] = true
    for _, d in ipairs(n.deps) do walk(d, itemId) end
  end
  local ohOff = PR.OHBlocked()
  for _, sl in ipairs(PR.SLOTS) do
    if not PR.char.off[sl.k] and not (ohOff and sl.k == "offhand") then
      local o = PR.Selected(sl)
      if o and not PR.Has(o.id) then
        for _, r in ipairs(o.req) do walk(r, o.id) end
      end
    end
  end
  local ids, order, done = {}, {}, {}
  for id in pairs(need) do ids[#ids + 1] = id end
  local function key(id) local n = PR.NODE[id]; return PR.PH_RANK[n.phase] * 1000 + n.i end
  while #order < #ids do
    local best
    for _, id in ipairs(ids) do
      if not done[id] then
        local ready = true
        for _, d in ipairs(PR.NODE[id].deps) do
          if need[d] and not done[d] then ready = false; break end
        end
        if ready and (not best or key(id) < key(best)) then best = id end
      end
    end
    if not best then break end
    done[best] = true
    order[#order + 1] = best
  end
  PR.route = { order = order, need = need, items = items }
  return PR.route
end

function PR.NextStep()
  local r = PR.route
  for _, id in ipairs(r.order) do
    if PR.Status(id) == "pending" then
      local ok = true
      for _, d in ipairs(PR.NODE[id].deps) do
        local ds = r.need[d] and PR.Status(d)
        if ds == "pending" or ds == "later" then ok = false; break end
      end
      if ok then return id end
    end
  end
end

function PR.ItemName(id)
  local name = GetItemInfo(id)
  return name or (PR.ITEM[id] and PR.ITEM[id].n) or ("item:" .. id)
end

-- ---------------------------------------------------------------------------
-- WoWSims link: same IndividualSimSettings protobuf the web guide builds, wrapped in a zlib stream.
-- WoW's Lua has no deflate, so it uses "stored" (uncompressed) deflate blocks: any zlib/pako
-- inflater, including the one WoWSims uses, reads them.
-- ---------------------------------------------------------------------------
PR.WEB_URL = "https://difusbisproroute.github.io/"
PR.SIM_URL = "https://www.wowsims.com/forever/warrior/protection/"
PR.SIM_URL_FURY = "https://www.wowsims.com/forever/warrior/dps/"
PR.SIM_URL_WL = "https://www.wowsims.com/forever/warlock/dps/"
PR.SIM_URL_MG = "https://www.wowsims.com/forever/mage/dps/"
PR.SIM_URL_PAL = { holy = "https://www.wowsims.com/forever/paladin/holy/", pprot = "https://www.wowsims.com/forever/paladin/protection/", ret = "https://www.wowsims.com/forever/paladin/retribution/" }
PR.WS_ORDER = { "head", "neck", "shoulder", "back", "chest", "wrist", "hands", "waist", "legs", "feet",
  "finger1", "finger2", "trinket1", "trinket2", "mainhand", "offhand", "ranged" }

local function pbVar(o, n)
  while n > 127 do o[#o + 1] = (n % 128) + 128; n = math.floor(n / 128) end
  o[#o + 1] = n
end
local function pbInt(o, f, n) if n and n > 0 then pbVar(o, f * 8); pbVar(o, n) end end
local function pbMsg(o, f, b)
  pbVar(o, f * 8 + 2); pbVar(o, #b)
  for i = 1, #b do o[#o + 1] = b[i] end
end

local function zlibStored(data)
  local out, n, pos = { 0x78, 0x01 }, #data, 1
  repeat
    local len = math.min(65535, n - pos + 1)
    out[#out + 1] = (pos + len > n) and 1 or 0          -- BFINAL + BTYPE=00 (stored)
    out[#out + 1] = len % 256; out[#out + 1] = math.floor(len / 256)
    local nlen = 65535 - len
    out[#out + 1] = nlen % 256; out[#out + 1] = math.floor(nlen / 256)
    for i = pos, pos + len - 1 do out[#out + 1] = data[i] end
    pos = pos + len
  until pos > n
  local a, b = 1, 0                                      -- Adler-32, big-endian
  for i = 1, n do a = (a + data[i]) % 65521; b = (b + a) % 65521 end
  out[#out + 1] = math.floor(b / 256); out[#out + 1] = b % 256
  out[#out + 1] = math.floor(a / 256); out[#out + 1] = a % 256
  return out
end

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function base64(bytes)
  local out, n = {}, #bytes
  for i = 1, n, 3 do
    local b1, b2, b3 = bytes[i], bytes[i + 1], bytes[i + 2]
    local v = b1 * 65536 + (b2 or 0) * 256 + (b3 or 0)
    local c1, c2 = math.floor(v / 262144) % 64, math.floor(v / 4096) % 64
    local c3, c4 = math.floor(v / 64) % 64, v % 64
    out[#out + 1] = B64:sub(c1 + 1, c1 + 1) .. B64:sub(c2 + 1, c2 + 1) ..
      (b2 and B64:sub(c3 + 1, c3 + 1) or "=") .. (b3 and B64:sub(c4 + 1, c4 + 1) or "=")
  end
  return table.concat(out)
end
PR._b64, PR._zlib = base64, zlibStored -- exposed for /difu debug
-- WoW Forever BiS List's WoWSims settings (talents, rotation, buffs): decode, splice our gear into its player message
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64MAP
local function b64dec(s)
  if not B64MAP then B64MAP = {}; for i = 1, 64 do B64MAP[B64:sub(i, i)] = i - 1 end end
  local out, bits, n = {}, 0, 0
  for i = 1, #s do
    local v = B64MAP[s:sub(i, i)]
    if v then
      bits = bits * 64 + v; n = n + 6
      if n >= 8 then n = n - 8; local p = 2 ^ n; local b = math.floor(bits / p); out[#out + 1] = b; bits = bits - b * p end
    end
  end
  return out
end
local function wsWithGear(b64, eq)
  local b, out, i = b64dec(b64), {}, 1
  local function rd() local x, m, c = 0, 1, 0; repeat c = b[i]; i = i + 1; x = x + (c % 128) * m; m = m * 128 until c < 128; return x end
  while i <= #b do
    local st = i
    local key = rd()
    local w, f, done = key % 8, math.floor(key / 8), false
    if w == 2 then
      local l = rd(); local d = i; i = i + l
      if f == 3 then local pl = {}; for j = d, d + l - 1 do pl[#pl + 1] = b[j] end; pbMsg(pl, 3, eq); pbMsg(out, 3, pl); done = true end
    elseif w == 0 then rd() elseif w == 1 then i = i + 8 elseif w == 5 then i = i + 4 end
    if not done then for j = st, i - 1 do out[#out + 1] = b[j] end end
  end
  return out
end
PR._wsWithGear = wsWithGear

function PR.SimURL()
  local bySlot = {}
  for _, sl in ipairs(PR.SLOTS) do bySlot[sl.k] = sl end
  local eq = {}
  for _, k in ipairs(PR.WS_ORDER) do
    local sl, it = bySlot[k], {}
    if sl and not PR.char.off[k] and not (k == "offhand" and PR.OHBlocked()) then
      local o = PR.Selected(sl)
      if o then pbInt(it, 1, o.id) end
      if PR.useEnchants and sl.ench and sl.ench.ws and not (PR.IsWL() and not PR.IsHeal() and k == "mainhand" and not (o and o.two)) then pbInt(it, 3, sl.ench.ws) end
    end
    pbMsg(eq, 1, it)
  end
  local wb = PR.WSBASE and PR.WSBASE[PR.spec]
  if wb then return "https://www.wowsims.com/forever/" .. wb[1] .. "/?i=gtrm#" .. base64(zlibStored(wsWithGear(wb[2], eq))) end
  local x = PR.XS()
  local pl = {}; pbInt(pl, 54, x and x.f54 or 2)
  if x and x.race then pbInt(pl, 1, x.race) elseif PR.IsMage() or PR.IsPal() then pbInt(pl, 1, 4) end
  pbMsg(pl, 3, eq) -- the Mage sim needs a race (4)        -- player: class Warrior, equipment
  local set = {}; pbInt(set, 15, 2); pbMsg(set, 3, pl)      -- settings: player
  if x then -- generated specs: their WoWSims page (Restoration Druid / Shaman have none: the WoWSims home)
    if not x.path then return "https://www.wowsims.com/forever/" end
    return "https://www.wowsims.com/forever/" .. x.path .. "/?i=g#" .. base64(zlibStored(set))
  end
  return (PR.SIM_URL_PAL[PR.spec] or PR.IsMage() and PR.SIM_URL_MG or PR.IsWL() and PR.SIM_URL_WL or PR.IsFury() and PR.SIM_URL_FURY or PR.SIM_URL) .. "?i=g#" .. base64(zlibStored(set))
end

-- ---------------------------------------------------------------------------
-- Import / export (same format as the web guide)
-- PR1;f=A;s=head:226869,...;h=id,id;d=step,step;k=step,step;x=slot,slot
-- ---------------------------------------------------------------------------
function PR.Export()
  PR.ComputeAuto()
  local sel, have, done, skip, off, later = {}, {}, {}, {}, {}, {}
  for _, sl in ipairs(PR.SLOTS) do
    local o = PR.Selected(sl)
    if not (sl.k == "offhand" and PR.OHBlocked()) then sel[#sel + 1] = sl.k .. ":" .. o.id end
    for _, opt in ipairs(PR.OptsFor(sl)) do
      if PR.Has(opt.id) then have[#have + 1] = tostring(opt.id) end
    end
    if PR.char.off[sl.k] then off[#off + 1] = sl.k end
  end
  for _, n in ipairs(PR.NODES) do
    local s = PR.Status(n.id)
    if s == "done" then done[#done + 1] = n.id elseif s == "skipped" then skip[#skip + 1] = n.id
    elseif s == "later" then later[#later + 1] = n.id end
  end
  return table.concat({ "PR1", "p=" .. PR.spec, "f=" .. PR.faction, "b=" .. (PR.BIS() and 1 or 0), "s=" .. table.concat(sel, ","), "h=" .. table.concat(have, ","),
    "d=" .. table.concat(done, ","), "k=" .. table.concat(skip, ","), "l=" .. table.concat(later, ","), "x=" .. table.concat(off, ","),
    PR.IsPal() and PR.ExportTalPal() or PR.IsWL() and PR.ExportTalWL() or
    "t=" .. string.format("a%d,d%d,s%d,t%d,c%d", PR.LiveRanks().anticip, PR.LiveRanks().deflect, PR.LiveRanks().shieldSpec, PR.LiveRanks().tough, PR.LiveRanks().cruelty or 0) }, ";")
end
-- Paladin talents read from the client (web keys pa, pd, pt, pp, cv)
function PR.ExportTalPal()
  local R, live = PR.LiveRanks()
  if not live then return "t=" end
  return string.format("t=pa%d,pd%d,pt%d,pp%d,cv%d", R.panticip or 0, R.pdeflect or 0, R.ptough or 0, R.pprec or 0, R.conv or 0)
end
-- Warlock talents, only when they were read from the client (the web marks them "read from the addon")
function PR.ExportTalWL()
  local sup, dev, live, rank = PR.WLRanks(true)
  if not live then return "t=" end
  if PR.IsMage() then return string.format("t=prec%d", rank) end
  return string.format(PR.spec == "demo" and "t=supD%d,dev%d" or "t=sup%d,dev%d", sup, dev)
end

function PR.Import(str)
  str = (str or ""):gsub("^%s+", ""):gsub("%s+$", "")
  if str:sub(1, 4) ~= "PR1;" then return false end
  local p = {}
  for kv in str:gmatch("[^;]+") do
    local k, v = kv:match("^(%a)=(.*)$")
    if k then p[k] = v end
  end
  local function split(v)
    local out = {}
    for x in (v or ""):gmatch("[^,]+") do out[#out + 1] = x end
    return out
  end
  if p.b == "1" or p.b == "0" then PR.char.phase = p.b == "1" and "bis" or "pre" end
  PR.ApplySpec(PR.SPEC_SLOTS[p.p] and p.p or PR.spec)
  local c = PR.char
  for _, e in ipairs(split(p.s)) do
    local k, id = e:match("^(%w+):(%d+)$")
    if k then c.sel[k] = tonumber(id) end
  end
  wipe(c.have); for _, id in ipairs(split(p.h)) do c.have[tonumber(id)] = true end
  wipe(c.steps)
  for _, id in ipairs(split(p.d)) do if PR.NODE[id] then c.steps[id] = "done" end end
  for _, id in ipairs(split(p.k)) do if PR.NODE[id] then c.steps[id] = "skipped" end end
  for _, id in ipairs(split(p.l)) do if PR.NODE[id] then c.steps[id] = "later" end end
  wipe(c.off); for _, k in ipairs(split(p.x)) do c.off[k] = true end
  return true
end

-- ---------------------------------------------------------------------------
-- Init and events
-- ---------------------------------------------------------------------------
local function charKey()
  return (UnitName("player") or "?") .. "-" .. (GetRealmName() or "?")
end

function PR.Init()
  DifusBisProRouteDB = DifusBisProRouteDB or {}
  local db = DifusBisProRouteDB
  db.chars = db.chars or {}
  if not db.lang then db.lang = (GetLocale():sub(1, 2) == "es") and "es" or "en" end
  PR.db = db
  PR.lang = db.lang
  PR.faction = (UnitFactionGroup("player") == "Horde") and "H" or "A"
  local c = db.chars[charKey()] or {}
  db.chars[charKey()] = c
  c.sel = c.sel or {}; c.have = c.have or {}; c.steps = c.steps or {}; c.off = c.off or {}
  c.bank = c.bank or {}; c.turnedIn = c.turnedIn or {}; c.presets = c.presets or {}
  c.showDone = (c.showDone == nil) and true or c.showDone
  PR.char = c
  local class = PR.PlayerClass()
  local specs = PR.ClassSpecs(PR.MyClass())
  if not c.selBySpec then c.selBySpec = { [specs[1]] = c.sel } end
  PR.ApplySpec(c.spec or specs[1])
  if not PR.CLASS_SPECS[class] then print("|cffc69b6dDifu'sBisProRoute|r: " .. PR.T("notSupported")) end
end

local function scanBank()
  if not PR.char then return end
  for id in pairs(PR.ITEM) do
    local inBank = (GetItemCount(id, true) or 0) - (GetItemCount(id) or 0)
    PR.char.bank[id] = inBank > 0 or nil
  end
  for _, id in ipairs(PR.VALOR_X[PR.SpecClass(PR.spec)] or PR.IsPal() and PR.VALOR_PAL or PR.IsMage() and PR.VALOR_MG or PR.IsWL() and PR.VALOR_WL or PR.VALOR_WR) do
    local inBank = (GetItemCount(id, true) or 0) - (GetItemCount(id) or 0)
    PR.char.bank[id] = inBank > 0 or nil
  end
end

local pending = false
function PR.Refresh(announce)
  if pending then return end
  pending = true
  C_Timer.After(0.3, function()
    pending = false
    if not PR.char then return end
    xpcall(PR.DoRefresh, PR.Err, announce)
  end)
end

-- cheap, coalesced UI repaint (no auto-detection, no route recompute)
local repaintPending = false
function PR.Repaint()
  if repaintPending then return end
  repaintPending = true
  C_Timer.After(0.5, function()
    repaintPending = false
    if PR.char and PR.UI and PR.UI.frame and PR.UI.frame:IsShown() and PR.UI.Update then xpcall(PR.UI.Update, PR.Err) end
  end)
end

-- ask the server for every guide item a few at a time after login, so tooltips are instant later
function PR.PrewarmItems()
  local req = (C_Item and C_Item.RequestLoadItemDataByID) or nil
  if not req then return end
  local ids = {}
  for id in pairs(PR.ITEM) do ids[#ids + 1] = id end
  local i = 0
  local function step()
    for _ = 1, 8 do
      i = i + 1
      local id = ids[i]
      if not id then return end
      if not GetItemInfo(id) then pcall(req, id) end
    end
    C_Timer.After(0.2, step)
  end
  C_Timer.After(3, step)
end

function PR.DoRefresh(announce)
    local oldRanks = PR.liveRanks
    PR.liveRanks = PR.ReadTalents()
    PR.baseCache = nil
    local function rk(r) return r and (r.anticip .. "," .. r.deflect .. "," .. r.shieldSpec .. "," .. r.tough .. "," .. (r.cruelty or 0) .. "," .. (r.panticip or 0) .. "," .. (r.pdeflect or 0) .. "," .. (r.ptough or 0) .. "," .. (r.pprec or 0) .. "," .. (r.conv or 0)) or "" end
    if rk(oldRanks) ~= rk(PR.liveRanks) then PR.InvalidateOpt() end
    if not PR.liveRanks and (PR.talentTries or 0) < 10 then
      PR.talentTries = (PR.talentTries or 0) + 1
      C_Timer.After(2, function() PR.Refresh(false) end)
    end
    local before = PR.auto or {}
    PR.ComputeAuto()
    PR.ComputeRoute()
    if announce then
      for id in pairs(PR.auto) do
        if not before[id] and PR.route.need[id] then
          print("|cffc69b6dDifu'sBisProRoute|r: " .. string.format(PR.T("autoDone"), PR.tx(PR.NODE[id].title)))
        end
      end
    end
    if PR.UI and PR.UI.Update then PR.UI.Update() end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(_, event, arg1)
  if event == "PLAYER_LOGIN" then
    PR.Init()
    for _, e in ipairs({ "QUEST_TURNED_IN", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED", "BANKFRAME_OPENED",
      "PLAYERBANKSLOTS_CHANGED", "UPDATE_FACTION", "SKILL_LINES_CHANGED", "CHARACTER_POINTS_CHANGED", "PLAYER_TALENT_UPDATE", "TRAIT_CONFIG_UPDATED", "ACTIVE_PLAYER_SPECIALIZATION_CHANGED", "SPELLS_CHANGED", "PLAYER_ENTERING_WORLD", "GET_ITEM_INFO_RECEIVED", "QUEST_LOG_UPDATE" }) do
      pcall(ev.RegisterEvent, ev, e)
    end
    -- only the player's stats, not every unit around you
    if ev.RegisterUnitEvent then pcall(ev.RegisterUnitEvent, ev, "UNIT_STATS", "player") else pcall(ev.RegisterEvent, ev, "UNIT_STATS") end
    PR.PrewarmItems()
    if PR.UI and PR.UI.Build then PR.UI.Build() end
    PR.Refresh(false)
    return
  end
  -- item data arriving from the server only changes names/icons: repaint, don't recompute everything
  if event == "GET_ITEM_INFO_RECEIVED" then
    if arg1 and PR.ITEM[arg1] then PR.Repaint() end
    return
  end
  if event == "UNIT_STATS" then
    if arg1 ~= "player" then return end
    PR.baseCache = nil; PR.Repaint(); return
  end
  if event == "QUEST_TURNED_IN" and arg1 then PR.char.turnedIn[arg1] = true end
  if event == "BANKFRAME_OPENED" or event == "PLAYERBANKSLOTS_CHANGED" then scanBank(); if PR.ScanBankLinks then PR.ScanBankLinks() end end
  PR.Refresh(event ~= "GET_ITEM_INFO_RECEIVED" and event ~= "QUEST_LOG_UPDATE")
end)

-- ---------------------------------------------------------------------------
-- Slash commands
-- ---------------------------------------------------------------------------
SLASH_DIFUSBISPROROUTE1 = "/difu"
SlashCmdList.DIFUSBISPROROUTE = function(msg)
  msg = (msg or ""):lower()
  local cmd, arg = msg:match("^(%S*)%s*(.-)$")
  if not PR.char then return end
  if cmd == "" then PR.UI.Toggle()
  elseif cmd == "export" then PR.UI.ShowIO("export")
  elseif cmd == "import" then PR.UI.ShowIO("import")
  elseif cmd == "sim" then PR.UI.ShowIO("sim")
  elseif cmd == "web" then PR.UI.ShowIO("web")
  elseif cmd == "lang" and (arg == "es" or arg == "en") then PR.db.lang = arg; PR.lang = arg; PR.UI.Relabel(); PR.Refresh(false)
  elseif cmd == "scale" and tonumber(arg) then
    local v = math.max(0.6, math.min(1.4, tonumber(arg)))
    PR.db.scale = v; if PR.UI.frame then PR.UI.frame:SetScale(v) end
  elseif cmd == "reset" then
    wipe(PR.char.sel); wipe(PR.char.have); wipe(PR.char.steps); wipe(PR.char.off)
    print("|cffc69b6dDifu'sBisProRoute|r: " .. PR.T("reset")); PR.Refresh(false)
  elseif cmd == "talentos" or cmd == "talents" then xpcall(PR.DumpTalents, PR.Err); PR.InvalidateOpt(); PR.Refresh(false)
  elseif cmd == "spec" and PR.SPEC_SLOTS[arg] then PR.ApplySpec(arg); if PR.UI.Relabel then PR.UI.Relabel() end; PR.Refresh(false)
  elseif cmd == "debug" then
    PR.ComputeAuto()
    print("|cffc69b6dDifu'sBisProRoute|r debug — " .. PR.faction .. ", " .. PR.lang)
    for _, n in ipairs(PR.NODES) do
      if PR.AUTO[n.id] then
        print(string.format("  %s: %s", n.id, PR.auto[n.id] and "|cff1eff00OK|r" or "|cff888888-|r"))
      end
    end
    print("  art: " .. tostring(PR.UI.artSource))
    print("  " .. string.format(PR.T("valor"), PR.ValorCount()) .. " | " .. string.format(PR.T("reals"), PR.CountReals()))
  else print("|cffc69b6dDifu'sBisProRoute|r: " .. PR.T("help")) end
end
