-- Difu'sBisProRoute: character-sheet style gear view (slots around a tank stats sheet) and slot flyout.
local ADDON, PR = ...
local UI = PR.UI

local LEFT = { "head", "neck", "shoulder", "back", "chest", "wrist" }
local RIGHT = { "hands", "waist", "legs", "feet", "finger1", "finger2", "trinket1", "trinket2" }
local BOTTOM = { "mainhand", "offhand", "ranged" }
local SLOT_SIZE, SLOT_GAP = 42, 8

local function H() return UI.H end
local function slotByKey(k) for _, s in ipairs(PR.SLOTS) do if s.k == k then return s end end end

local function fmtInt(x) return string.format("%d", math.floor(x + 0.5)) end
local function fmtPct2(x) return string.format("%.2f%%", x) end
local function fmtPct1(x) return string.format("%.1f%%", x) end
local function fmtPct1Plain(x) return string.format("%.1f", x) end
local function delta(d, fmt, lowerBetter)
  if math.abs(d) < 0.005 then return "" end
  local good = (lowerBetter and d < 0) or (not lowerBetter and d > 0)
  return "  " .. (good and H().GOOD or H().BAD) .. (d > 0 and "+" or "") .. fmt(d) .. "|r"
end

-- ---------------------------------------------------------------------------
-- Stats sheet (center)
-- ---------------------------------------------------------------------------
local SECTIONS_PROT = {
  { title = "secCaps", bars = {
    { "D", "defL", "defCap", fmtInt }, { "hit", "hitL", "hitCap", fmtPct1 },
    { "exp", "expL", "expCap", fmtPct1 }, { "full", "crushL", "crushCap", fmtPct2 } } },
  { title = "secAvoid", lines = {
    { "miss", "missL", fmtPct2 }, { "dodge", "dodgeL", fmtPct2 }, { "parry", "parryL", fmtPct2 },
    { "block", "blockL", fmtPct2 }, { "avoid", "avoidL", fmtPct2, true } } },
  { title = "secSurv", lines = {
    { "hp", "maxHp", fmtInt, true }, { "sta", "staL", fmtInt }, { "armor", "armorL", fmtInt },
    { "dr", "drL", fmtPct1 }, { "bv", "bvL", fmtInt }, { "nr", "natL", fmtInt }, { "fr", "fireL", fmtInt } } },
  { title = "secOff", lines = {
    { "str", "strL", fmtInt }, { "ap", "apL", fmtInt }, { "critP", "critL", fmtPct1 },
    { "ep", "epL", fmtPct1Plain, true } } },
}
local SECTIONS_FURY = {
  { title = "secCapsF", bars = {
    { "hit", "hitL", "hitCap", fmtPct1 }, { "exp", "expL", "expCap", fmtPct1 } } },
  { title = "secOffF", lines = {
    { "crit", "critTot", fmtPct1, true }, { "ap", "apTot", fmtInt }, { "str", "strT", fmtInt }, { "agi", "agiT", fmtInt },
    { "ep", "epL", fmtPct1Plain, true } } },
  { title = "secMiscF", lines = {
    { "mh", "mhL", fmtPct1Plain }, { "oh", "ohL", fmtPct1Plain }, { "hp", "maxHp", fmtInt, true }, { "armor", "armorL", fmtInt } } },
}

-- Paladin sheets: Protection without the expertise bar, Retribution (two-hander), Holy (healer, no hit cap)
local SECTIONS_PPROT = {
  { title = "secCaps", bars = {
    { "D", "defL", "defCap", fmtInt }, { "hit", "hitL", "hitCap", fmtPct1 }, { "full", "crushL", "crushCap", fmtPct2 } } },
  SECTIONS_PROT[2], SECTIONS_PROT[3], SECTIONS_PROT[4],
}
-- BiS: every melee / tank sheet shows the 5% expertise cap
local SECTIONS_PPROT_X = {
  { title = "secCaps", bars = {
    { "D", "defL", "defCap", fmtInt }, { "hit", "hitL", "hitCap", fmtPct1 },
    { "exp", "expL", "expCap", fmtPct1 }, { "full", "crushL", "crushCap", fmtPct2 } } },
  SECTIONS_PROT[2], SECTIONS_PROT[3], SECTIONS_PROT[4],
}
local SECTIONS_RET = {
  { title = "secCapsF", bars = { { "hit", "hitL", "hitCap", fmtPct1 } } },
  SECTIONS_FURY[2],
  { title = "secMiscF", lines = {
    { "mh", "mhL", fmtPct1Plain }, { "sp", "spL", fmtInt }, { "int", "intT", fmtInt }, { "hp", "maxHp", fmtInt, true }, { "armor", "armorL", fmtInt } } },
}
local SECTIONS_HEAL = {
  { title = "secHealH", lines = {
    { "heal", "healL", fmtInt, true }, { "crit", "critWL", fmtPct2, true }, { "mp5", "mp5L", fmtInt }, { "ep", "epL", fmtPct1Plain, true } } },
  { title = "secMiscWL", lines = {
    { "int", "intT", fmtInt }, { "spi", "spiT", fmtInt }, { "sta", "staL", fmtInt }, { "armor", "armorL", fmtInt } } },
}
local SECTIONS_WL = {
  { title = "secCapsWL", bars = { { "hit", "hitWL", "hitCap", fmtPct1 } } },
  { title = "secSpellWL", lines = {
    { "sp", "spL", fmtInt, true }, { "school", "schoolL", fmtInt },
    { "crit", "critWL", fmtPct2, true }, { "ep", "epL", fmtPct1Plain, true } } },
  { title = "secMiscWL", lines = {
    { "int", "intT", fmtInt }, { "sta", "staL", fmtInt }, { "spi", "spiT", fmtInt }, { "mp5", "mp5L", fmtInt }, { "pen", "penL", fmtInt } } },
}

-- compact sheet: caps as a 2-column grid of thin bars (long notes in the tooltip), tables in two columns
local ROW_H, HDR_H, CAP_H, COL_GAP, NUM_W = 17, 20, 30, 12, 54

local function sectionHeader(parent, x, y, w)
  local hdr = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  hdr:SetPoint("TOPLEFT", x, y); hdr:SetSize(w, HDR_H)
  hdr:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 8, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
  hdr:SetBackdropColor(0.22, 0.15, 0.08, 1); hdr:SetBackdropBorderColor(0.55, 0.42, 0.22, 1)
  hdr.text = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormal"); hdr.text:SetPoint("LEFT", 8, 0)
  hdr.c1 = hdr:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); hdr.c1:SetPoint("RIGHT", -(6 + NUM_W), 0)
  hdr.c2 = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); hdr.c2:SetPoint("RIGHT", -6, 0)
  return hdr
end

local function capTip(self)
  local row = self.row
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:SetText((row.label:GetText() or "") .. "  " .. (row.value:GetText() or ""), 1, 0.82, 0)
  if row.tip and row.tip ~= "" then GameTooltip:AddLine(row.tip, 0.8, 0.8, 0.8, true) end
  GameTooltip:Show()
end

local function buildStats(parent, w, SECTIONS)
  local st = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  st:SetWidth(w)
  H().backdrop(st, 0.92)
  st:SetBackdropColor(0.05, 0.045, 0.04, 0.92)
  st:SetBackdropBorderColor(0.55, 0.45, 0.25, 0.9)
  st.title = st:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"); st.title:SetPoint("TOP", -8, -8)
  -- the model line lives in the tooltip of a small (i) next to the title
  st.model = st:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); st.model:Hide()
  local info = CreateFrame("Frame", nil, st); info:SetSize(16, 16); info:SetPoint("LEFT", st.title, "RIGHT", 4, 0)
  info.t = info:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); info.t:SetPoint("CENTER"); info.t:SetText("(i)")
  info:EnableMouse(true)
  info:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText(st.title:GetText() or "", 1, 0.82, 0)
    GameTooltip:AddLine(st.model:GetText() or "", 0.8, 0.8, 0.8, true); GameTooltip:Show()
  end)
  info:SetScript("OnLeave", function() GameTooltip:Hide() end)
  st.talents = st:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); st.talents:SetPoint("TOP", 0, -28)
  st.talents:SetWidth(w - 20)
  st.preview = st:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); st.preview:SetPoint("TOP", st.talents, "BOTTOM", 0, -2)
  st.preview:SetWidth(w - 20)
  -- everything below the header sits on a body frame that moves down when the talent line wraps
  local body = CreateFrame("Frame", nil, st); body:SetPoint("TOPLEFT", 0, -60); body:SetWidth(w)
  st.body = body
  st.secs = {}
  local inner = w - 20
  local y = 0
  -- caps (bars) first, full width
  for si, sec in ipairs(SECTIONS) do
    if sec.bars then
      local s = { hdr = sectionHeader(body, 10, y, inner), items = {} }
      y = y - HDR_H - 5
      local n = #sec.bars
      local cw = n == 1 and inner - 8 or (inner - 8 - 16) / 2
      for bi, b in ipairs(sec.bars) do
        local col = (n == 1) and 0 or ((bi - 1) % 2)
        local cx = 14 + col * (cw + 16)
        local cy = y - math.floor((bi - 1) / (n == 1 and 1 or 2)) * CAP_H
        local row = {}
        row.label = body:CreateFontString(nil, "OVERLAY", "GameFontNormal"); row.label:SetPoint("TOPLEFT", cx, cy)
        row.value = body:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); row.value:SetPoint("TOPRIGHT", body, "TOPLEFT", cx + cw, cy)
        row.note = body:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        row.note:SetPoint("LEFT", row.label, "RIGHT", 6, 0); row.note:SetPoint("RIGHT", row.value, "LEFT", -6, 0)
        row.note:SetJustifyH("LEFT"); row.note:SetWordWrap(false)
        local bar = CreateFrame("StatusBar", nil, body)
        bar:SetPoint("TOPLEFT", cx, cy - 15); bar:SetSize(cw, 6)
        bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
        bar.bg = bar:CreateTexture(nil, "BACKGROUND"); bar.bg:SetAllPoints(); bar.bg:SetColorTexture(0.16, 0.13, 0.10, 1)
        row.bar = bar
        local hit = CreateFrame("Frame", nil, body); hit:SetPoint("TOPLEFT", cx, cy + 2); hit:SetSize(cw, CAP_H - 6)
        hit:EnableMouse(true); hit.row = row
        hit:SetScript("OnEnter", capTip); hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
        row.spec = b
        s.items[#s.items + 1] = row
      end
      y = y - math.ceil(n / (n == 1 and 1 or 2)) * CAP_H - 2
      st.secs[si] = s
    end
  end
  -- tables: each section goes to the shorter of two columns
  local cw = (inner - COL_GAP) / 2
  local colY = { y, y }
  for si, sec in ipairs(SECTIONS) do
    if not sec.bars then
      local c = (colY[2] > colY[1]) and 2 or 1
      local x0 = 10 + (c - 1) * (cw + COL_GAP)
      local cy = colY[c] - 4
      local s = { hdr = sectionHeader(body, x0, cy, cw), items = {} }
      cy = cy - HDR_H - 2
      for li, l in ipairs(sec.lines or {}) do
        local row = {}
        local stripe = body:CreateTexture(nil, "BACKGROUND", nil, 2)
        stripe:SetPoint("TOPLEFT", x0, cy + 2); stripe:SetSize(cw, ROW_H)
        stripe:SetColorTexture(1, 0.85, 0.6, (li % 2 == 1) and 0.05 or 0)
        row.label = body:CreateFontString(nil, "OVERLAY", l[4] and "GameFontNormalSmall" or "GameFontHighlightSmall")
        row.label:SetPoint("TOPLEFT", x0 + 6, cy)
        row.value = body:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); row.value:SetPoint("TOPRIGHT", body, "TOPLEFT", x0 + cw - 6, cy)
        row.live = body:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); row.live:SetPoint("TOPRIGHT", body, "TOPLEFT", x0 + cw - 6 - NUM_W, cy)
        row.live:SetJustifyH("RIGHT"); row.live:SetWidth(NUM_W)
        row.label:SetPoint("RIGHT", row.live, "LEFT", -4, 0); row.label:SetJustifyH("LEFT"); row.label:SetWordWrap(false)
        row.spec = l
        s.items[#s.items + 1] = row
        cy = cy - ROW_H
      end
      colY[c] = cy - 2
      st.secs[si] = s
    end
  end
  st.bodyH = -math.min(colY[1], colY[2]) + 6
  body:SetHeight(st.bodyH)
  st:SetHeight(60 + st.bodyH)
  st.sections = SECTIONS
  return st
end

-- header height follows the talent/preview lines (they can wrap for long build notes)
local function layoutStats(st)
  local hh = 28 + math.max(12, st.talents:GetStringHeight() or 12)
  local pv = st.preview:GetText()
  if pv and pv ~= "" then hh = hh + 2 + (st.preview:GetStringHeight() or 12) end
  hh = math.floor(hh + 8)
  st.body:ClearAllPoints(); st.body:SetPoint("TOPLEFT", 0, -hh)
  st:SetHeight(hh + st.bodyH)
end

function UI.UpdateStats()
  local st = UI.stats
  if not st or not PR.char then return end
  local fury, wl = PR.IsFury(), PR.IsWL()
  local M = wl and PR.WMODEL or fury and PR.MEL().M or PR.TK().M
  local heal = PR.IsHeal()
  local SECTIONS = st.sections
  local a = PR.Calc()
  local p = UI.preview and PR.Calc(UI.preview.slot, UI.preview.opt) or nil
  local v = p or a
  st.title:SetText(PR.T(heal and "capsH" or wl and "capsWL" or fury and "capsF" or "capsT"))
  st.model:SetText(PR.T(heal and "modelH" or wl and "modelWL" or fury and "modelF" or "model"))
  -- the plan always assumes the build's talents; each one is green when you have it, red when it is missing
  local R, live = PR.LiveRanks()
  local parts, miss = {}, false
  for _, t in ipairs(PR.ReqTalents()) do
    local have = R[t[1]] or 0
    if t[1] == "prec" then have = live and have or t[3] end
    local ok = (not live) or have >= t[3]
    if not ok then miss = true end
    local txt1 = string.format("%s %d/%d", t[2], live and have or t[3], t[3])
    parts[#parts + 1] = live and ((ok and "|cff1eff00" or "|cffe5604f") .. txt1 .. "|r") or txt1
  end
  local txt = table.concat(parts, " · ")
  if wl then
    local C = PR.CASTER[PR.spec]
    if C and (C.critTal or 0) > 0 then txt = txt .. "  |cff9d9d9d(" .. string.format(PR.T("mageCritNote"), C.critNote, C.critTal) .. ")|r" end
  end
  if PR.XS() then -- generated specs: the WFB build notes (the plan assumes them)
    local n = PR.XS().notes or {}
    st.talents:SetText(#n > 0 and ("|cff9d9d9d" .. string.format(PR.T("talBuildX"), table.concat(n, " · ")) .. "|r") or "")
  elseif #parts == 0 then st.talents:SetText("") -- Holy: no talent changes a cap
  elseif not live then st.talents:SetText("|cffe5604f" .. string.format(PR.T("talentsDefWL"), txt) .. "|r")
  else st.talents:SetText(string.format(PR.T("talentsReq"), txt)) end
  local L = PR.Live()
  st.preview:SetText(p and (PR.T("ifPick") .. " " .. H().qualityHex(UI.preview.opt.q) .. PR.ItemName(UI.preview.opt.id) .. "|r")
    or (miss and ("|cffe5604f" .. PR.T("talentsMiss") .. "|r") or ""))
  for si, sec in ipairs(SECTIONS) do
    local s = st.secs[si]
    s.hdr.text:SetText(PR.T(sec.title))
    s.hdr.c1:SetText(sec.lines and PR.T("now") or "")
    s.hdr.c2:SetText(sec.lines and PR.T("plan") or "")
    for _, row in ipairs(s.items) do
      local sp = row.spec
      local key = sp[1]
      local fmt = row.bar and sp[4] or sp[3]
      if row.bar then
        local cap = (key == "exp" and PR.ExpOn()) and PR.ExpCap() or M[sp[3]]
        local capped = v[key] >= cap
        row.label:SetText(PR.T(sp[2]))
        row.value:SetText((capped and H().GOOD or "|cffffffff") .. fmt(v[key]) .. "|r |cff9d9d9d/ " .. fmt(cap) .. "|r" .. (p and delta(v[key] - a[key], fmt) or ""))
        row.bar:SetMinMaxValues(0, cap); row.bar:SetValue(math.min(cap, v[key]))
        if capped then row.bar:SetStatusBarColor(0.30, 0.75, 0.38)
        elseif key == "hit" or key == "exp" then row.bar:SetStatusBarColor(0.80, 0.62, 0.25)
        else row.bar:SetStatusBarColor(0.75, 0.18, 0.12) end
        if key == "D" then row.note:SetText(v.crit <= 0 and PR.T("critImm") or string.format(PR.T("critN"), v.crit))
        elseif key == "full" then row.note:SetText(string.format(PR.T("sbN"), v.full + 75))
        elseif key == "hit" and wl then
          local sup, _, _, rank = PR.WLRanks()
          local _, tn, _, mx = PR.HitTalent()
          row.note:SetText(string.format(PR.T("hitNoteWL"), tn, rank, mx, PR.T("talBuild"), sup, v.ghit or 0))
        elseif key == "hit" then local oh = PR.PeekOpt and PR.PeekOpt(false); if oh then row.note:SetText(string.format(PR.T(fury and "hitNoteF" or "hitNote"), oh.hit + (v.hit - (v.ghit or v.hit)))) else row.note:SetText("") end
        elseif key == "exp" and PR.ExpOn() then row.note:SetText(string.format(PR.T("expNoteB")))
        elseif key == "exp" and fury then row.note:SetText(string.format(PR.T("expNoteF")))
        else row.note:SetText("") end
        row.tip = row.note:GetText() or ""
        if #row.tip > 30 then row.note:SetText("") end
      else
        row.label:SetText(PR.T(sp[2]))
        row.value:SetText(fmt(v[key]) .. (p and delta(v[key] - a[key], fmt) or ""))
        row.live:SetText(L[key] and fmt(L[key]) or "-")
      end
    end
  end
  layoutStats(st)
end

-- ---------------------------------------------------------------------------
-- Slot buttons
-- ---------------------------------------------------------------------------
-- planned enchant of a slot (a one-hand Warlock weapon takes none) and what the equipped piece has
local INV = { head = 1, neck = 2, shoulder = 3, back = 15, chest = 5, wrist = 9, hands = 10, waist = 6, legs = 7, feet = 8,
  finger1 = 11, finger2 = 12, trinket1 = 13, trinket2 = 14, mainhand = 16, offhand = 17, ranged = 18 }
local function plannedEnch(sl, o)
  if not sl or not sl.ench or PR.char.off[sl.k] then return nil end
  if PR.IsWL() and sl.k == "mainhand" and not (o and o.two) then return nil end
  if sl.k == "offhand" and PR.OHBlocked() then return nil end
  return sl.ench
end
local function shortEnch(n) return n:match("^Enchant [%a ]- %- (.+)$") or n end
-- nil = nothing equipped there, 0 = equipped without enchant, else the enchant id
local function equippedEnch(k)
  if PR.OtherClass() then return nil end -- planning another class: your gear does not apply
  local link = INV[k] and GetInventoryItemLink and GetInventoryItemLink("player", INV[k])
  if not link then return nil end
  local id, en = link:match("item:(%d+):(%d*)")
  return tonumber(en or "") or 0, tonumber(id)
end

local function slotButton(parent, key, side)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(SLOT_SIZE, SLOT_SIZE)
  b.key, b.side = key, side
  b.bg = b:CreateTexture(nil, "BACKGROUND"); b.bg:SetAllPoints(); b.bg:SetColorTexture(0, 0, 0, 0.8)
  b.icon = b:CreateTexture(nil, "ARTWORK"); b.icon:SetPoint("TOPLEFT", 2, -2); b.icon:SetPoint("BOTTOMRIGHT", -2, 2)
  b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  b.border = b:CreateTexture(nil, "OVERLAY"); b.border:SetAllPoints(); b.border:SetTexture("Interface\\Common\\WhiteIconFrame")
  b.check = b:CreateTexture(nil, "OVERLAY", nil, 2); b.check:SetSize(16, 16); b.check:SetPoint("BOTTOMRIGHT", 3, -3)
  b.check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
  b.warn = b:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"); b.warn:SetPoint("TOPRIGHT", -3, -1); b.warn:SetText("!"); b.warn:SetTextColor(1, 0.3, 0.25)
  b.off = b:CreateTexture(nil, "OVERLAY", nil, 3); b.off:SetAllPoints(); b.off:SetColorTexture(0, 0, 0, 0.7)
  -- enchant badge (bottom left): the slot has a planned enchant; red when your equipped piece has none
  b.ench = b:CreateTexture(nil, "OVERLAY", nil, 4); b.ench:SetSize(14, 14); b.ench:SetPoint("BOTTOMLEFT", -2, -2)
  b.ench:SetTexture("Interface\\Icons\\Trade_Engraving"); b.ench:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  b.hl = b:CreateTexture(nil, "HIGHLIGHT"); b.hl:SetAllPoints(); b.hl:SetColorTexture(1, 0.82, 0, 0.18)
  b.label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  b.label:SetWidth(150); b.label:SetWordWrap(false)
  if side == "left" then b.label:SetPoint("LEFT", b, "RIGHT", 6, 0); b.label:SetJustifyH("LEFT")
  elseif side == "right" then b.label:SetPoint("RIGHT", b, "LEFT", -6, 0); b.label:SetJustifyH("RIGHT")
  else b.label:SetPoint("TOP", b, "BOTTOM", 0, -2); b.label:SetJustifyH("CENTER"); b.label:SetWidth(120) end
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b:SetScript("OnClick", function(self, mouse)
    if mouse == "RightButton" then
      PR.char.off[key] = not PR.char.off[key] or nil; PR.Refresh(false); return
    end
    if key == "offhand" and PR.OHBlocked() then return end
    if UI.fly and UI.fly:IsShown() and UI.fly.key == key then UI.fly:Hide() else UI.OpenFlyout(self) end
  end)
  b:SetScript("OnEnter", function(self)
    local sl = slotByKey(key); local o = PR.Selected(sl)
    H().showItemTooltip(self, o.id)
    local en = plannedEnch(sl, o)
    if en then
      GameTooltip:AddLine(" ")
      GameTooltip:AddLine(PR.T("enchL") .. ": " .. en.n, 0.12, 1, 0.12, true)
      -- the item link carries the enchant effect id, the same id the guide keeps (WoWSims "ws")
      local eq = equippedEnch(key)
      if eq == 0 then GameTooltip:AddLine(PR.T("enchMissNow"), 1, 0.4, 0.3, true)
      elseif eq and eq == en.ws then GameTooltip:AddLine(PR.T("enchHasNow"), 0.12, 1, 0.12, true)
      elseif eq then
        GameTooltip:AddLine(PR.T("enchWrongNow"), 1, 0.65, 0.1, true)
        GameTooltip:AddLine(string.format("enchant id %d / %d", eq, en.ws or 0), 0.5, 0.5, 0.5) -- yours / the guide's, to report a mismatch
      end
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(string.format(PR.T("slotHint"), #PR.OptsFor(sl)), 1, 0.82, 0, true)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  return b
end

local function refreshSlot(b)
  local sl = slotByKey(b.key)
  if not sl then b:Hide(); b.label:Hide(); return end -- the spec has no such slot (a Mage has no off hand)
  b:Show()
  local o = PR.Selected(sl)
  b.icon:SetTexture(PR.GetItemIcon(o.id) or 134400)
  local c = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[o.q or 1]
  if c then b.border:SetVertexColor(c.r, c.g, c.b) end
  b.check:SetShown(PR.Has(o.id))
  b.warn:SetShown(o.verify and true or false)
  b.off:SetShown(PR.char.off[b.key] and true or false)
  b.icon:SetDesaturated(PR.char.off[b.key] and true or false)
  local en = plannedEnch(sl, o)
  -- enchant badge only as a warning: your equipped piece in this slot lacks the guide's enchant
  local eqE = en and equippedEnch(b.key)
  b.ench:SetShown(eqE ~= nil and eqE ~= false and eqE ~= en.ws)
  if eqE == 0 then b.ench:SetVertexColor(1, 0.3, 0.25) else b.ench:SetVertexColor(1, 0.65, 0.1) end -- red: none, orange: another one
  -- like the web: SLOT (grey) / item name (quality colour) / EP / enchant. The icon already carries the
  -- "you own it" check; the enchant line gets its own check only when the planned item is equipped and enchanted.
  local own = ""
  local enTag = ""
  if en then
    local eqEn, eqId = equippedEnch(b.key)
    if eqId == o.id then
      if eqEn == en.ws then enTag = "  |TInterface\\RAIDFRAME\\ReadyCheck-Ready:12:12|t"
      elseif eqEn and eqEn > 0 then enTag = "  |cffffa61a" .. PR.T("enchWrongShort") .. "|r"
      else enTag = "  |cffe5604f" .. PR.T("enchMissShort") .. "|r" end
    end
  end
  if b.key == "offhand" and PR.OHBlocked() then
    b.icon:SetTexture(134400); b.icon:SetDesaturated(true); b.off:Show(); b.check:Hide(); b.warn:Hide()
    b.label:SetText("|cff9d9d9d" .. string.upper(PR.tx(sl.n)) .. "|r\n|cff9d9d9d" .. PR.T("ohTwo") .. "|r")
  elseif PR.char.off[b.key] then
    b.label:SetText("|cff9d9d9d" .. string.upper(PR.tx(sl.n)) .. "|r\n|cffe5604f" .. PR.T("offTag") .. "|r\n|cff9d9d9d" .. PR.T("offHint") .. "|r")
  else
    b.label:SetText("|cff9d9d9d" .. string.upper(PR.tx(sl.n)) .. "|r\n" .. H().qualityHex(o.q) .. PR.ItemName(o.id) ..
      "|r\n|cffc69b6d" .. string.format("%.1f EP", PR.EP(o, sl.k)) .. "|r" .. own ..
      (en and ("\n|cff1eff00" .. shortEnch(en.n) .. "|r" .. enTag) or ""))
  end
  b.label:SetWordWrap(true)
end

-- ---------------------------------------------------------------------------
-- Flyout with the 3 options
-- ---------------------------------------------------------------------------
local function buildFlyout()
  local fl = CreateFrame("Frame", "DifusBisProRouteFlyout", UI.frame, "BackdropTemplate")
  fl:SetFrameStrata("DIALOG"); fl:SetToplevel(true)
  fl:SetSize(360, 10)
  H().backdrop(fl, 1)
  fl:SetBackdropColor(0.06, 0.05, 0.04, 0.98)
  fl:SetBackdropBorderColor(1, 0.82, 0, 1)
  fl:EnableMouse(true)
  fl.title = fl:CreateFontString(nil, "OVERLAY", "GameFontNormal"); fl.title:SetPoint("TOPLEFT", 12, -10)
  fl.rows = {}
  for i = 1, 5 do
    local r = CreateFrame("Button", nil, fl, "BackdropTemplate")
    r:SetSize(336, 58); r:SetPoint("TOPLEFT", 12, -30 - (i - 1) * 62)
    r:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
      edgeSize = 10, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(40, 40); r.icon:SetPoint("LEFT", 8, 0)
    r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    r.iconBorder = r:CreateTexture(nil, "OVERLAY"); r.iconBorder:SetTexture("Interface\\Common\\WhiteIconFrame")
    r.iconBorder:SetPoint("TOPLEFT", r.icon, -1, 1); r.iconBorder:SetPoint("BOTTOMRIGHT", r.icon, 1, -1)
    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); r.name:SetPoint("TOPLEFT", 56, -7); r.name:SetPoint("RIGHT", -80, 0); r.name:SetJustifyH("LEFT")
    r.src = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); r.src:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -2); r.src:SetPoint("RIGHT", -80, 0); r.src:SetJustifyH("LEFT")
    r.delta = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); r.delta:SetPoint("TOPLEFT", r.src, "BOTTOMLEFT", 0, -2); r.delta:SetPoint("RIGHT", -8, 0); r.delta:SetJustifyH("LEFT")
    r.have = CreateFrame("CheckButton", nil, r, "UICheckButtonTemplate"); r.have:SetSize(22, 22); r.have:SetPoint("TOPRIGHT", -54, -4)
    r.haveLbl = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); r.haveLbl:SetPoint("LEFT", r.have, "RIGHT", 0, 0); r.haveLbl:SetWidth(52); r.haveLbl:SetJustifyH("LEFT")
    r.tags = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); r.tags:SetPoint("TOPRIGHT", -8, -32)
    local hl = r:CreateTexture(nil, "HIGHLIGHT"); hl:SetAllPoints(); hl:SetColorTexture(1, 0.82, 0, 0.10)
    r:SetScript("OnClick", function(self)
      PR.char.sel[fl.key] = self.opt.id; PR.char.off[fl.key] = nil; PR.char.lastPre = nil; UI.preview = nil; fl:Hide(); PR.Refresh(false)
    end)
    r:SetScript("OnEnter", function(self) UI.OptEnter(self, { id = self.opt.id, slot = fl.key }) end)
    r:SetScript("OnLeave", function() UI.OptLeave() end)
    r.have:SetScript("OnClick", function(self)
      PR.char.have[r.opt.id] = self:GetChecked() and true or nil; PR.Refresh(false)
    end)
    fl.rows[i] = r
  end
  fl.ignore = CreateFrame("CheckButton", nil, fl, "UICheckButtonTemplate"); fl.ignore:SetSize(22, 22)
  fl.ignore.label = fl:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); fl.ignore.label:SetPoint("LEFT", fl.ignore, "RIGHT", 2, 0)
  fl.ignore:SetScript("OnClick", function(self) PR.char.off[fl.key] = self:GetChecked() and true or nil; PR.Refresh(false) end)
  fl:SetScript("OnHide", function() if UI.preview then UI.preview = nil; xpcall(UI.UpdateStats, PR.Err) end end)
  tinsert(UISpecialFrames, "DifusBisProRouteFlyout")
  fl:Hide()
  UI.fly = fl
  return fl
end

local function fillFlyout()
  local fl = UI.fly
  if not fl or not fl:IsShown() then return end
  local sl = slotByKey(fl.key)
  local cur = PR.Selected(sl)
  local base = PR.Calc()
  fl.title:SetText(PR.tx(sl.n) .. (sl.ench and ("  |cff9d9d9d" .. sl.ench.n .. "|r") or ""))
  local opts = PR.OptsFor(sl)
  for i, r in ipairs(fl.rows) do
    local o = opts[i]
    if o then
      r.opt = o
      r.icon:SetTexture(PR.GetItemIcon(o.id) or 134400)
      local c = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[o.q or 1]
      if c then r.iconBorder:SetVertexColor(c.r, c.g, c.b) end
      r.name:SetText(H().qualityHex(o.q) .. PR.ItemName(o.id) .. "|r")
      r.src:SetText(PR.tx(o.src))
      r.delta:SetText(o.id == cur.id and ("|cffffd100" .. PR.T("cur") .. "|r") or UI.DeltaText(base, PR.Calc(sl.k, o)))
      local tags = {}
      if PR.hasTag(o, "wfb" .. PR.faction) then tags[#tags + 1] = H().GOLD .. "WFB|r" end
      if PR.hasTag(o, "wtbc") then tags[#tags + 1] = "|cff5aa2ffWTBC|r" end
      if o.verify then tags[#tags + 1] = "|cffe5604f!|r" end
      r.tags:SetText(table.concat(tags, " "))
      local owned = PR.Owned(o.id)
      r.have:SetChecked(owned ~= nil or PR.char.have[o.id] == true); r.have:SetEnabled(owned == nil)
      r.haveLbl:SetText(owned and (H().GOOD .. PR.T(owned) .. "|r") or PR.T("have"))
      if o.id == cur.id then
        r:SetBackdropColor(0.25, 0.18, 0.05, 0.9); r:SetBackdropBorderColor(1, 0.82, 0, 1)
      else
        r:SetBackdropColor(0.10, 0.09, 0.08, 0.9); r:SetBackdropBorderColor(0.4, 0.36, 0.3, 1)
      end
      r:Show()
    else r:Hide() end
  end
  local n = math.min(4, #opts)
  fl.ignore:ClearAllPoints(); fl.ignore:SetPoint("TOPLEFT", 12, -30 - n * 62)
  fl.ignore:SetChecked(PR.char.off[fl.key] and true or false)
  fl.ignore.label:SetText(PR.T("ignore"))
  fl:SetHeight(30 + n * 62 + 32)
end

function UI.OpenFlyout(b)
  local fl = UI.fly or buildFlyout()
  fl.key = b.key
  fl:ClearAllPoints()
  if b.side == "left" then fl:SetPoint("TOPLEFT", b, "TOPRIGHT", 8, 0)
  elseif b.side == "right" then fl:SetPoint("TOPRIGHT", b, "TOPLEFT", -8, 0)
  else fl:SetPoint("BOTTOM", b, "TOP", 0, 8) end
  fl:Show()
  fillFlyout()
end

-- ---------------------------------------------------------------------------
-- Doll layout
-- ---------------------------------------------------------------------------
function UI.BuildDoll(content)
  local W = H().ROW_W
  local d = CreateFrame("Frame", nil, content)
  d:SetWidth(W)
  d.slots = {}
  local colH = #RIGHT * (SLOT_SIZE + SLOT_GAP) - SLOT_GAP
  for i, k in ipairs(LEFT) do
    local b = slotButton(d, k, "left")
    -- spread the 6 left slots over the same height as the 8 right ones
    local step = (colH - SLOT_SIZE) / (#LEFT - 1)
    b:SetPoint("TOPLEFT", 0, -math.floor((i - 1) * step))
    d.slots[k] = b
  end
  for i, k in ipairs(RIGHT) do
    local b = slotButton(d, k, "right")
    b:SetPoint("TOPRIGHT", 0, -(i - 1) * (SLOT_SIZE + SLOT_GAP))
    d.slots[k] = b
  end
  local statsW = W - 2 * (SLOT_SIZE + 160)
  if statsW < 220 then statsW = W - 2 * (SLOT_SIZE + 12) end
  local st = buildStats(d, statsW, SECTIONS_PROT)
  st:SetPoint("TOP", d, "TOP", 0, 0)
  local stF = buildStats(d, statsW, SECTIONS_FURY)
  stF:SetPoint("TOP", d, "TOP", 0, 0); stF:Hide()
  local stW = buildStats(d, statsW, SECTIONS_WL)
  stW:SetPoint("TOP", d, "TOP", 0, 0); stW:Hide()
  local stPP = buildStats(d, statsW, SECTIONS_PPROT)
  stPP:SetPoint("TOP", d, "TOP", 0, 0); stPP:Hide()
  local stR = buildStats(d, statsW, SECTIONS_RET)
  stR:SetPoint("TOP", d, "TOP", 0, 0); stR:Hide()
  local stH = buildStats(d, statsW, SECTIONS_HEAL)
  local stPX = buildStats(d, statsW, SECTIONS_PPROT_X)
  stPX:SetPoint("TOP", d, "TOP", 0, 0); stPX:Hide()
  local stRX = buildStats(d, statsW, { { title = "secCapsF", bars = { { "hit", "hitL", "hitCap", fmtPct1 }, { "exp", "expL", "expCap", fmtPct1 } } }, SECTIONS_RET[2], SECTIONS_RET[3] })
  stRX:SetPoint("TOP", d, "TOP", 0, 0); stRX:Hide()
  UI.statsBis = { pprot = stPX, bear = stPX, ret = stRX }
  stH:SetPoint("TOP", d, "TOP", 0, 0); stH:Hide()
  UI.statsBySpec = { prot = st, fury = stF, aff = stW, demo = stW, destro = stW, arcane = stW, fire = stW, frost = stW,
    pprot = stPP, ret = stR, holy = stH }
  for k, x in pairs(PR.XSPEC or {}) do
    UI.statsBySpec[k] = x.kind == "melee" and stF or x.kind == "tank" and stPP or x.kind == "healer" and stH or stW
  end
  UI.stats = st
  d.statsW = statsW
  d.colH = colH
  d.bottom = {}
  for i, k in ipairs(BOTTOM) do
    local b = slotButton(d, k, "bottom")
    d.slots[k] = b
    d.bottom[i] = b
  end
  d:Hide()
  UI.doll = d
end

function UI.UpdateDoll()
  local d = UI.doll
  if not d then return end
  -- labels sit beside the icons only when the stats sheet leaves room
  local roomy = d.statsW <= H().ROW_W - 2 * (SLOT_SIZE + 160)
  for k, b in pairs(d.slots) do
    refreshSlot(b)
    b.label:SetShown((roomy or b.side == "bottom") and slotByKey(b.key) ~= nil)
  end
  for _, sheet in pairs(UI.statsBySpec) do sheet:Hide() end -- (a sheet shared by several specs is hidden more than once)
  for _, sheet in pairs(UI.statsBis or {}) do sheet:Hide() end
  local sheet = (PR.ExpOn() and UI.statsBis and UI.statsBis[PR.spec]) or UI.statsBySpec[PR.spec]
  if sheet then sheet:Show() end
  UI.stats = sheet or UI.stats
  UI.UpdateStats()
  local top = math.max(d.colH, UI.stats:GetHeight()) + 14
  local total = #BOTTOM * SLOT_SIZE + (#BOTTOM - 1) * 150
  for i, b in ipairs(d.bottom) do
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", d, "TOPLEFT", (H().ROW_W - total) / 2 + (i - 1) * (SLOT_SIZE + 150), -top)
  end
  d:SetHeight(top + SLOT_SIZE + 46) -- room for the 3-line labels under the weapons
  fillFlyout()
end
