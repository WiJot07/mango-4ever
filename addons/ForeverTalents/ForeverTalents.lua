-- ForeverTalents: all three talent trees side by side (WoW 1.12.1, Lua 5.0).
-- Replaces the stock talent window. Delete this folder to get it back.

local NUM_COLUMNS = 4
local MIN_TIERS = 7
local ICON = 39
local FRAME = 42
local STEP_X = 64
local STEP_Y = 62
local TREE_W = 300
local TREE_GAP = 6
local TOP = 64
local HEADER = 76
local BOTTOM = 20
local POINTS_PER_TIER = 5
local SUMMARY_W = 290
local LINE_H = 14

local GOLD = { 1.0, 0.82, 0.0 }
local GREEN = { 0.1, 1.0, 0.1 }
local GREY = { 0.35, 0.35, 0.35 }

local frame, trees
local numTiers = MIN_TIERS

local function SetColor(texture, color, alpha)
    texture:SetTexture(color[1], color[2], color[3], alpha or 1)
end

local function TalentPoints()
    local points = UnitCharacterPoints("player")
    return points or 0
end

local function CellOffset(tier, column)
    local gridW = NUM_COLUMNS * STEP_X
    local x = (TREE_W - gridW) / 2 + (column - 1) * STEP_X + (STEP_X - FRAME) / 2
    local y = HEADER + (tier - 1) * STEP_Y
    return x, y
end

-- Background art: four pieces, as the stock window draws it.
local function MakeBackground(tree)
    local pieces = {
        { "TopLeft", 0, 0, 256 / 320, 256 / 384 },
        { "TopRight", 256 / 320, 0, 64 / 320, 256 / 384 },
        { "BottomLeft", 0, 256 / 384, 256 / 320, 128 / 384 },
        { "BottomRight", 256 / 320, 256 / 384, 64 / 320, 128 / 384 },
    }
    local w = tree:GetWidth()
    local h = tree:GetHeight()
    tree.background = {}
    for i = 1, 4 do
        local p = pieces[i]
        local t = tree:CreateTexture(nil, "BACKGROUND")
        t:SetPoint("TOPLEFT", tree, "TOPLEFT", p[2] * w, -p[3] * h)
        t:SetWidth(p[4] * w)
        t:SetHeight(p[5] * h)
        t.suffix = p[1]
        tree.background[i] = t
    end
    local shade = tree:CreateTexture(nil, "BORDER")
    shade:SetAllPoints(tree)
    shade:SetTexture(0, 0, 0, 0.35)
end

local function MakeButton(tree)
    local b = CreateFrame("Button", nil, tree)
    b:SetWidth(FRAME)
    b:SetHeight(FRAME)
    b:SetFrameLevel(tree:GetFrameLevel() + 3)
    b:RegisterForClicks("LeftButtonUp")

    b.edge = b:CreateTexture(nil, "BACKGROUND")
    b.edge:SetAllPoints(b)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetWidth(ICON)
    b.icon:SetHeight(ICON)
    b.icon:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    b.rankBg = b:CreateTexture(nil, "OVERLAY")
    b.rankBg:SetWidth(16)
    b.rankBg:SetHeight(14)
    b.rankBg:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 2, -2)
    b.rankBg:SetTexture(0, 0, 0, 0.85)
    b.rank = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    b.rank:SetPoint("CENTER", b.rankBg, "CENTER", 0, 0)

    -- The HIGHLIGHT layer shows only while the mouse is over the button.
    local glow = b:CreateTexture(nil, "HIGHLIGHT")
    glow:SetAllPoints(b.icon)
    glow:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
    glow:SetBlendMode("ADD")

    b:SetScript("OnClick", function()
        LearnTalent(this.tab, this.index)
    end)
    b:SetScript("OnEnter", function()
        GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
        GameTooltip:SetTalent(this.tab, this.index)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return b
end

-- A line between two cells; L-shaped when they differ in both tier and column.
local function DrawLine(tree, fromTier, fromCol, toTier, toCol, color)
    local lines = tree.lines
    local function Segment(x1, y1, x2, y2)
        tree.lineCount = tree.lineCount + 1
        local t = lines[tree.lineCount]
        if not t then
            t = tree.lineLayer:CreateTexture(nil, "ARTWORK")
            lines[tree.lineCount] = t
        end
        SetColor(t, color)
        local left = math.min(x1, x2) - 1
        local top = math.min(y1, y2) - 1
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", tree, "TOPLEFT", left, -top)
        t:SetWidth(math.abs(x2 - x1) + 3)
        t:SetHeight(math.abs(y2 - y1) + 3)
        t:Show()
    end
    local fx, fy = CellOffset(fromTier, fromCol)
    local tx, ty = CellOffset(toTier, toCol)
    local half = FRAME / 2
    fx = fx + half
    tx = tx + half
    if fromTier == toTier then
        fy = fy + half
        Segment(fx, fy, tx, fy)
    elseif fromCol == toCol then
        Segment(fx, fy + FRAME, tx, ty)
    else
        fy = fy + half
        Segment(fx, fy, tx, fy)
        Segment(tx, fy, tx, ty)
    end
end

local function UpdateTree(tab)
    local tree = trees[tab]
    local name, iconTexture, pointsSpent, background = GetTalentTabInfo(tab)
    if not name then
        tree:Hide()
        return
    end
    tree:Show()
    tree.title:SetText(name)
    tree.tabIcon:SetTexture(iconTexture)
    tree.spent:SetText(pointsSpent or 0)
    if background then
        for i = 1, 4 do
            local t = tree.background[i]
            t:SetTexture("Interface\\TalentFrame\\" .. background .. "-" .. t.suffix)
        end
    end

    local free = TalentPoints()
    tree.lineCount = 0
    local cells = {}
    local count = GetNumTalents(tab) or 0
    for index = 1, count do
        local tName, icon, tier, column, rank, maxRank = GetTalentInfo(tab, index)
        if tName then
            local b = tree.buttons[index]
            if not b then
                b = MakeButton(tree)
                tree.buttons[index] = b
            end
            b.tab = tab
            b.index = index
            local x, y = CellOffset(tier, column)
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", tree, "TOPLEFT", x, -y)
            b.icon:SetTexture(icon)
            b.rank:SetText(rank)
            b:Show()
            cells[index] = { tier = tier, column = column, rank = rank, maxRank = maxRank }

            -- Prerequisites: GetTalentPrereqs returns tier, column, met for each.
            local prereqs = { GetTalentPrereqs(tab, index) }
            local prereqsMet = true
            local i = 1
            while prereqs[i] do
                local met = prereqs[i + 2]
                if not met then
                    prereqsMet = false
                end
                DrawLine(tree, prereqs[i], prereqs[i + 1], tier, column, met and GOLD or GREY)
                i = i + 3
            end

            local tierOpen = (pointsSpent or 0) >= (tier - 1) * POINTS_PER_TIER
            local canLearn = tierOpen and prereqsMet and rank < maxRank and free > 0
            if rank > 0 then
                SetColor(b.edge, rank >= maxRank and GOLD or (canLearn and GREEN or GOLD))
                b.icon:SetVertexColor(1, 1, 1)
                b.rank:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
            elseif canLearn then
                SetColor(b.edge, GREEN)
                b.icon:SetVertexColor(1, 1, 1)
                b.rank:SetTextColor(GREEN[1], GREEN[2], GREEN[3])
            else
                SetColor(b.edge, GREY)
                b.icon:SetVertexColor(0.35, 0.35, 0.35)
                b.rank:SetTextColor(0.6, 0.6, 0.6)
            end
            if rank == 0 and not canLearn then
                b.rank:Hide()
                b.rankBg:Hide()
            else
                b.rank:Show()
                b.rankBg:Show()
            end
        end
    end
    for index = count + 1, table.getn(tree.buttons) do
        tree.buttons[index]:Hide()
    end
    for i = tree.lineCount + 1, table.getn(tree.lines) do
        tree.lines[i]:Hide()
    end
end

-- Bonus column: sums what the learned ranks give, from Bonuses.lua.
local function FormatValue(value, unit)
    local text
    if math.floor(value) == value then
        text = string.format("%d", value)
    else
        text = string.format("%.1f", value)
    end
    if value > 0 then
        text = "+" .. text
    end
    return text .. unit
end

local function SummaryLine(index)
    local panel = frame.summary
    local row = panel.rows[index]
    if not row then
        row = {}
        row.label = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.label:SetJustifyH("LEFT")
        row.label:SetWidth(SUMMARY_W - 70)
        row.value = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        row.value:SetJustifyH("RIGHT")
        row.value:SetWidth(56)
        panel.rows[index] = row
    end
    local y = -10 - (index - 1) * LINE_H
    row.label:ClearAllPoints()
    row.label:SetPoint("TOPLEFT", panel, "TOPLEFT", 10, y)
    row.value:ClearAllPoints()
    row.value:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -10, y)
    row.label:Show()
    row.value:Show()
    return row
end

local function SortedKeys(map)
    local keys = {}
    for key in pairs(map) do
        table.insert(keys, key)
    end
    table.sort(keys)
    return keys
end

local function UpdateSummary()
    local data = ForeverTalentsBonuses or {}
    local active, inactive, abilities = {}, {}, {}
    for tab = 1, (GetNumTalentTabs() or 0) do
        for index = 1, (GetNumTalents(tab) or 0) do
            local name, _, _, _, rank = GetTalentInfo(tab, index)
            local entry = name and data[name]
            if entry and rank and rank > 0 then
                if entry.ability then
                    local note = ""
                    if entry.status == "placeholder" then
                        note = " (not active yet)"
                    elseif entry.status == "part" then
                        note = " (partly)"
                    end
                    abilities[name .. note] = true
                end
                for _, line in ipairs(entry) do
                    local value = line.values[rank]
                    if value then
                        local group = line.off and inactive or active
                        local key = line.label .. "\001" .. line.unit
                        group[key] = (group[key] or 0) + value * line.sign
                    end
                end
            end
        end
    end

    local count = 0
    local function Heading(text)
        count = count + 1
        local row = SummaryLine(count)
        row.label:SetText(text)
        row.label:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
        row.value:SetText("")
    end
    local function Lines(group, dim)
        for _, key in ipairs(SortedKeys(group)) do
            local _, _, label, unit = string.find(key, "^(.-)\001(.*)$")
            count = count + 1
            local row = SummaryLine(count)
            row.label:SetText(label)
            row.value:SetText(FormatValue(group[key], unit))
            if dim then
                row.label:SetTextColor(0.5, 0.5, 0.5)
                row.value:SetTextColor(0.5, 0.5, 0.5)
            else
                row.label:SetTextColor(1, 1, 1)
                row.value:SetTextColor(GREEN[1], GREEN[2], GREEN[3])
            end
        end
    end

    Heading("Talent bonuses")
    if next(active) then
        Lines(active, false)
    else
        count = count + 1
        local row = SummaryLine(count)
        row.label:SetText("None yet")
        row.label:SetTextColor(0.6, 0.6, 0.6)
        row.value:SetText("")
    end
    if next(abilities) then
        count = count + 1
        SummaryLine(count).label:SetText("")
        SummaryLine(count).value:SetText("")
        Heading("Abilities")
        for _, name in ipairs(SortedKeys(abilities)) do
            count = count + 1
            local row = SummaryLine(count)
            row.label:SetText(name)
            row.label:SetTextColor(1, 1, 1)
            row.value:SetText("")
        end
    end
    if next(inactive) then
        count = count + 1
        SummaryLine(count).label:SetText("")
        SummaryLine(count).value:SetText("")
        Heading("Not active on this server yet")
        Lines(inactive, true)
    end
    for i = count + 1, table.getn(frame.summary.rows) do
        frame.summary.rows[i].label:Hide()
        frame.summary.rows[i].value:Hide()
    end
end

local function Update()
    if not frame or not frame:IsShown() then
        return
    end
    frame.unspent:SetText(TalentPoints())
    for tab = 1, 3 do
        UpdateTree(tab)
    end
    UpdateSummary()
end

local function CountTiers()
    local most = MIN_TIERS
    for tab = 1, (GetNumTalentTabs() or 0) do
        for index = 1, (GetNumTalents(tab) or 0) do
            local _, _, tier = GetTalentInfo(tab, index)
            if tier and tier > most then
                most = tier
            end
        end
    end
    return most
end

local function MakeTree(tab)
    local tree = CreateFrame("Frame", nil, frame)
    tree:SetWidth(TREE_W)
    tree:SetHeight(HEADER + numTiers * STEP_Y + BOTTOM)
    tree:SetPoint("TOPLEFT", frame, "TOPLEFT", 12 + (tab - 1) * (TREE_W + TREE_GAP), -TOP)
    MakeBackground(tree)

    tree.lineLayer = CreateFrame("Frame", nil, tree)
    tree.lineLayer:SetAllPoints(tree)
    tree.lineLayer:SetFrameLevel(tree:GetFrameLevel() + 1)

    tree.tabIcon = tree:CreateTexture(nil, "ARTWORK")
    tree.tabIcon:SetWidth(40)
    tree.tabIcon:SetHeight(40)
    tree.tabIcon:SetPoint("TOPLEFT", tree, "TOPLEFT", 60, -16)

    tree.spentBg = tree:CreateTexture(nil, "OVERLAY")
    tree.spentBg:SetWidth(22)
    tree.spentBg:SetHeight(15)
    tree.spentBg:SetPoint("BOTTOMRIGHT", tree.tabIcon, "BOTTOMRIGHT", 8, -4)
    tree.spentBg:SetTexture(0, 0, 0, 0.85)
    tree.spent = tree:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    tree.spent:SetPoint("CENTER", tree.spentBg, "CENTER", 0, 0)

    tree.title = tree:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    tree.title:SetPoint("LEFT", tree.tabIcon, "RIGHT", 12, 0)

    local rule = tree:CreateTexture(nil, "ARTWORK")
    rule:SetHeight(2)
    rule:SetPoint("TOPLEFT", tree, "TOPLEFT", 16, -(HEADER - 12))
    rule:SetPoint("TOPRIGHT", tree, "TOPRIGHT", -16, -(HEADER - 12))
    rule:SetTexture(0.6, 0.45, 0.2, 0.8)

    tree.buttons = {}
    tree.lines = {}
    tree.lineCount = 0
    return tree
end

local function Create()
    numTiers = CountTiers()
    frame = CreateFrame("Frame", "ForeverTalentsFrame", UIParent)
    frame:SetWidth(24 + 3 * TREE_W + 3 * TREE_GAP + SUMMARY_W)
    frame:SetHeight(TOP + HEADER + numTiers * STEP_Y + BOTTOM + 14)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    frame:SetFrameStrata("HIGH")
    if frame.SetToplevel then frame:SetToplevel(true) end
    frame:EnableMouse(true)
    frame:SetMovable(true)
    if frame.SetClampedToScreen then frame:SetClampedToScreen(true) end
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function() this:StartMoving() end)
    frame:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
    frame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 11, right = 12, top = 12, bottom = 11 },
    })
    frame:Hide()
    tinsert(UISpecialFrames, "ForeverTalentsFrame")

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", frame, "TOP", 0, -20)
    title:SetText(TALENTS or "Talents")

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -6, -6)

    frame.unspent = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    frame.unspent:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -44, -22)
    local label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    label:SetPoint("RIGHT", frame.unspent, "LEFT", -10, 0)
    label:SetText("Unspent Talents")

    -- Reset uses the GM command, so it works only on a GM account.
    local reset = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    reset:SetWidth(120)
    reset:SetHeight(22)
    reset:SetPoint("TOPLEFT", frame, "TOPLEFT", 20, -18)
    reset:SetText("Reset Talents")
    reset:SetScript("OnClick", function()
        StaticPopup_Show("FOREVERTALENTS_RESET")
    end)

    local panel = CreateFrame("Frame", nil, frame)
    panel:SetWidth(SUMMARY_W)
    panel:SetHeight(HEADER + numTiers * STEP_Y + BOTTOM)
    panel:SetPoint("TOPLEFT", frame, "TOPLEFT", 12 + 3 * (TREE_W + TREE_GAP), -TOP)
    local panelBg = panel:CreateTexture(nil, "BACKGROUND")
    panelBg:SetAllPoints(panel)
    panelBg:SetTexture(0, 0, 0, 0.5)
    panel.rows = {}
    frame.summary = panel

    trees = {}
    for tab = 1, 3 do
        trees[tab] = MakeTree(tab)
    end
    frame:SetScript("OnShow", function()
        PlaySound("TalentScreenOpen")
        Update()
    end)
    frame:SetScript("OnHide", function()
        PlaySound("TalentScreenClose")
    end)
end

local function Toggle()
    if UnitLevel("player") < 10 then
        return
    end
    if not frame then
        Create()
    end
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
    end
end

StaticPopupDialogs["FOREVERTALENTS_RESET"] = {
    text = "Reset all your talents? (GM command)",
    button1 = YES or "Yes",
    button2 = NO or "No",
    OnAccept = function()
        SendChatMessage(".reset talents " .. UnitName("player"), "SAY")
    end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
}

-- The N key and the talent micro button both call ToggleTalentFrame.
ToggleTalentFrame = Toggle

local events = CreateFrame("Frame")
events:RegisterEvent("CHARACTER_POINTS_CHANGED")
events:RegisterEvent("SPELLS_CHANGED")
events:RegisterEvent("PLAYER_LEVEL_UP")
events:SetScript("OnEvent", Update)

SLASH_FOREVERTALENTS1 = "/ft"
SlashCmdList["FOREVERTALENTS"] = Toggle
