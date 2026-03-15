-- HL Rally - cl_categories.lua
-- Global category vote HUD panel.
-- Shown as a sidebar during PODIUM and WAITING states.
-- Clicking a row casts/changes your vote (sends hlr_cast_vote to server).
-- No full-screen category select — car select opens directly.

------------------------------------------------------------
-- STATE (updated by server via hlr_vote_state)
------------------------------------------------------------
local catList    = {}   -- array of { name, votes }
local activeCat  = ""   -- globally resolved active category name ("" = all)
local myVote     = ""   -- this client's current vote name

-- Vote phase countdown (set by hlr_vote_phase net message, read by cl_carselect.lua)
HLR_VOTE_PHASE_REMAINING  = 0
HLR_VOTE_PHASE_TOTAL      = 0
HLR_VOTE_PHASE_LAST_UPDATE = 0  -- CurTime() when we last received a server update

------------------------------------------------------------
-- NET: receive vote state from server
------------------------------------------------------------
net.Receive("hlr_vote_state", function()
    activeCat = net.ReadString()

    local count = net.ReadUInt(8)
    catList = {}
    for i = 1, count do
        table.insert(catList, {
            name  = net.ReadString(),
            votes = net.ReadUInt(8),
        })
    end

    myVote = net.ReadString()

    -- Refresh panel if it's open
    if IsValid(HLR_VotePanelFrame) then
        HLR_RefreshVotePanel()
    elseif HLR_VOTE_PHASE_REMAINING > 0 then
        -- Vote phase is active but panel wasn't open yet (categories just arrived)
        HLR_OpenVotePanel()
    end
end)

------------------------------------------------------------
-- VOTE PANEL (interactive DPanel sidebar)
------------------------------------------------------------
HLR_VotePanelFrame = nil

local PANEL_W = 260
local ROW_H   = 44
local HEADER_H = 28
local FOOTER_H = 28

local function PanelHeight()
    return HEADER_H + (#catList * ROW_H) + FOOTER_H + 12
end

function HLR_RefreshVotePanel()
    if not IsValid(HLR_VotePanelFrame) then return end
    HLR_VotePanelFrame:InvalidateLayout(true)
    -- DPanel has no Repaint() — InvalidateLayout(true) is enough to trigger a repaint
end

function HLR_OpenVotePanel()
    if IsValid(HLR_VotePanelFrame) then HLR_VotePanelFrame:Remove() end
    if #catList == 0 then return end

    -- Enable system cursor so players can click the vote panel even while in a vehicle
    gui.EnableScreenClicker(true)

    local scrW, scrH = ScrW(), ScrH()

    local frame = vgui.Create("DPanel")
    frame:SetSize(PANEL_W, PanelHeight())
    frame:SetPos(scrW - PANEL_W - 12, scrH * 0.28)
    frame:SetMouseInputEnabled(true)
    frame.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(8, 12, 22, 210))
        draw.RoundedBox(6, 0, 0, w, HEADER_H, Color(18, 50, 110, 240))
        local header = activeCat ~= "" and ("Active: " .. activeCat) or "Vote for next category"
        draw.SimpleText(header, "DermaDefaultBold",
            w/2, HEADER_H/2, Color(170, 210, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    HLR_VotePanelFrame = frame

    -- Total votes for bar scaling
    local function TotalVotes()
        local t = 0
        for _, cat in ipairs(catList) do t = t + cat.votes end
        return math.max(t, 1)
    end

    -- Row buttons
    local rows = {}
    for i, cat in ipairs(catList) do
        local row = vgui.Create("DPanel", frame)
        row:SetPos(4, HEADER_H + (i-1) * ROW_H + 6)
        row:SetSize(PANEL_W - 8, ROW_H - 4)
        row:SetMouseInputEnabled(true)
        row:SetCursor("hand")

        row.Paint = function(self, w, h)
            local isMyVote = (myVote == cat.name)
            local isActive = (activeCat == cat.name)
            local hov      = self:IsHovered()

            local bg = isMyVote and Color(22, 70, 160, 230)
                     or hov      and Color(28, 42, 80, 220)
                     or            Color(14, 20, 44, 200)
            draw.RoundedBox(3, 0, 0, w, h, bg)

            -- Vote bar
            local frac = cat.votes / TotalVotes()
            local barCol = isMyVote and Color(50, 130, 230, 180) or Color(35, 70, 130, 150)
            draw.RoundedBox(2, 0, h - 6, math.floor(w * frac), 6, barCol)

            -- Selected marker bar
            if isMyVote then
                draw.RoundedBox(2, 0, 0, 4, h, Color(80, 160, 255))
            end

            -- Category name
            local nameCol = isActive and Color(255, 215, 0)
                          or isMyVote and Color(140, 200, 255)
                          or Color(210, 215, 240)
            local prefix = isMyVote and "► " or "  "
            draw.SimpleText(prefix .. cat.name, "DermaDefaultBold",
                10, h/2 - 7, nameCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            -- Vote count
            draw.SimpleText(tostring(cat.votes) .. " vote" .. (cat.votes ~= 1 and "s" or ""),
                "DermaDefault", w - 8, h/2 - 7, Color(160, 170, 200),
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

            -- "Click to vote" hint on hover
            if hov then
                local hintTxt = isMyVote and "click to clear" or "click to vote"
                draw.SimpleText(hintTxt, "DermaDefault",
                    w/2, h - 10, Color(120, 140, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        row.OnMousePressed = function(self, mBtn)
            if mBtn ~= MOUSE_LEFT then return end
            -- Toggle: clicking own vote clears it
            local newVote = (myVote == cat.name) and "" or cat.name
            myVote = newVote   -- optimistic local update
            net.Start("hlr_cast_vote")
                net.WriteString(newVote)
            net.SendToServer()
        end

        rows[i] = row
    end

    -- Footer hint (also shows vote phase countdown when active)
    local footer = vgui.Create("DLabel", frame)
    footer:SetPos(0, HEADER_H + #catList * ROW_H + 6)
    footer:SetSize(PANEL_W, FOOTER_H)
    footer:SetContentAlignment(5)
    footer:SetTextColor(Color(110, 120, 150))
    footer.Think = function(self)
        -- Interpolate remaining time client-side between server updates
        local elapsed  = CurTime() - (HLR_VOTE_PHASE_LAST_UPDATE or 0)
        local localRem = math.max(0, (HLR_VOTE_PHASE_REMAINING or 0) - elapsed)
        if localRem > 0 then
            self:SetText(string.format("Votación termina en %ds", math.ceil(localRem)))
            self:SetTextColor(Color(180, 200, 100))
        else
            self:SetText("Click para votar")
            self:SetTextColor(Color(110, 120, 150))
        end
    end
end

function HLR_CloseVotePanel()
    if IsValid(HLR_VotePanelFrame) then
        HLR_VotePanelFrame:Remove()
        HLR_VotePanelFrame = nil
    end
    gui.EnableScreenClicker(false)
end

------------------------------------------------------------
-- ACTIVE CATEGORY CHIP (drawn in HUD during WAITING)
------------------------------------------------------------
function HLR_DrawActiveCategoryChip()
    if activeCat == "" then return end

    local scrW, scrH = ScrW(), ScrH()
    local text = "Categoría activa: " .. activeCat

    surface.SetFont("DermaDefaultBold")
    local tw = select(1, surface.GetTextSize(text))

    local chipW = tw + 24
    local chipH = 22
    local cx    = scrW/2 - chipW/2
    local cy    = scrH * 0.72 - 34

    draw.RoundedBox(4, cx, cy, chipW, chipH, Color(15, 55, 120, 210))
    draw.SimpleText(text, "DermaDefaultBold",
        scrW/2, cy + chipH/2, Color(160, 210, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

------------------------------------------------------------
-- OPEN/CLOSE based on race state
------------------------------------------------------------
hook.Add("hlr_RaceStateChanged", "hlr_VotePanelState", function(newState)
    if newState == RACE_STATE_PODIUM or newState == RACE_STATE_WAITING then
        timer.Simple(0.3, function()
            if HLR_CLIENT_RACE_STATE == RACE_STATE_PODIUM or
               HLR_CLIENT_RACE_STATE == RACE_STATE_WAITING then
                HLR_OpenVotePanel()
            end
        end)
    else
        HLR_CloseVotePanel()
    end
end)

-- Vote phase countdown (this file is included last, so this receiver wins).
-- Handles: updating the countdown globals, opening vote panel, and triggering car select.
net.Receive("hlr_vote_phase", function()
    local prevRem = HLR_VOTE_PHASE_REMAINING
    HLR_VOTE_PHASE_REMAINING  = net.ReadFloat()
    HLR_VOTE_PHASE_TOTAL      = net.ReadFloat()
    HLR_VOTE_PHASE_LAST_UPDATE = CurTime()

    HLR_Info("[VOTE-PHASE] t=%.2f | rem=%.1f (was %.1f) | state=%d | panelOpen=%s",
        CurTime(), HLR_VOTE_PHASE_REMAINING, prevRem,
        HLR_CLIENT_RACE_STATE, tostring(IsValid(HLR_VotePanelFrame)))

    if HLR_VOTE_PHASE_REMAINING > 0 then
        -- Phase active: open vote panel so players can vote
        if not IsValid(HLR_VotePanelFrame) then
            HLR_Info("[VOTE-PHASE] Opening vote panel (first arrival with rem > 0)")
            HLR_OpenVotePanel()
        end
    else
        -- Phase ended: server resolved votes, now open car select with filtered list
        HLR_Info("[VOTE-PHASE] Phase ENDED — triggering car select (state=%d)", HLR_CLIENT_RACE_STATE)
        if HLR_CLIENT_RACE_STATE == RACE_STATE_WAITING then
            timer.Simple(0.3, function()
                if HLR_CLIENT_RACE_STATE == RACE_STATE_WAITING then
                    HLR_Info("[VOTE-PHASE] Requesting filtered vehicle list for car select")
                    HLR_RefreshVehicleList()
                    -- Car select opens automatically when vehicle list arrives
                else
                    HLR_Info("[VOTE-PHASE] State changed to %d before car select — skipping",
                        HLR_CLIENT_RACE_STATE)
                end
            end)
        end
    end
end)

-- Also open on initial join if already in the right state (mid-game join, no vote phase)
hook.Add("InitPostEntity", "hlr_VotePanelInit", function()
    timer.Simple(3, function()
        if HLR_CLIENT_RACE_STATE == RACE_STATE_PODIUM or
           HLR_CLIENT_RACE_STATE == RACE_STATE_WAITING then
            HLR_OpenVotePanel()
        end
    end)
end)
