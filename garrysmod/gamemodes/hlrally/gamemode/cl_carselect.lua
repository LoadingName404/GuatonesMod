-- HL Rally - cl_carselect.lua
-- Vehicle selection menu with 3D model preview and ready confirmation.

local carSelectFrame
local vehicleList    = {}
local selectedKey    = ""
local requestSent    = false

------------------------------------------------------------
-- REQUEST LIST
------------------------------------------------------------
local function RequestVehicleList()
    requestSent = true
    net.Start(NET_VEHICLE_LIST)
    net.SendToServer()
end

-- Global: clear cache and re-request (called after category change)
function HLR_RefreshVehicleList()
    vehicleList = {}
    requestSent = false
    RequestVehicleList()
end

net.Receive(NET_VEHICLE_LIST, function()
    vehicleList = {}
    local count = net.ReadUInt(8)
    for i = 1, count do
        local key   = net.ReadString()
        local name  = net.ReadString()
        local model = net.ReadString()
        table.insert(vehicleList, { key=key, name=name, model=model })
    end

    HLR_Info("[VEHICLE-LIST] t=%.2f | count=%d | votePhaseRem=%.1f | state=%d | frameOpen=%s",
        CurTime(), #vehicleList, HLR_VOTE_PHASE_REMAINING or 0,
        HLR_CLIENT_RACE_STATE or -1, tostring(IsValid(carSelectFrame)))

    -- Open or refresh the car select menu
    if IsValid(carSelectFrame) then
        -- Menu already open — rebuild with new (possibly filtered) list
        HLR_Info("[VEHICLE-LIST] Rebuilding open car select with new list")
        carSelectFrame:Remove()
        HLR_OpenCarSelect()
    elseif HLR_CLIENT_RACE_STATE == RACE_STATE_WAITING then
        -- Menu not open yet (fresh request after race reset) — open it now
        HLR_Info("[VEHICLE-LIST] Opening car select (state=WAITING, no open frame)")
        HLR_OpenCarSelect()
    else
        HLR_Info("[VEHICLE-LIST] List stored but NOT opening car select (state=%d)", HLR_CLIENT_RACE_STATE)
    end
end)

net.Receive(NET_VEHICLE_SELECT, function()
    local key     = net.ReadString()
    local success = net.ReadBool()
    if success then
        selectedKey = key
        for _, v in ipairs(vehicleList) do
            if v.key == key then
                HLR_HUD_ShowMessage("Vehicle: " .. v.name, Color(100,220,100), 3)
                return
            end
        end
        HLR_HUD_ShowMessage("Vehicle confirmed!", Color(100,220,100), 2)
    end
end)

-- Lobby status — reopen menu after reset
net.Receive("hlr_lobby_status", function()
    HLR_LOBBY_TOTAL    = net.ReadUInt(8)
    HLR_LOBBY_LOADED   = net.ReadUInt(8)
    HLR_LOBBY_READY    = net.ReadUInt(8)
    HLR_LOBBY_GRACE_END = net.ReadFloat()   -- CurTime() + secs remaining, or 0

    local voteBlock = (HLR_VOTE_PHASE_REMAINING or 0) > 0
    HLR_Info("[LOBBY-STATUS] t=%.2f | state=%d | ready=%d | votePhaseRem=%.1f | carSelectBlocked=%s",
        CurTime(), HLR_CLIENT_RACE_STATE, HLR_LOBBY_READY,
        HLR_VOTE_PHASE_REMAINING or 0, tostring(voteBlock))

    -- Don't open car select if the first-race vote phase is still running
    if HLR_CLIENT_RACE_STATE == RACE_STATE_WAITING and HLR_LOBBY_READY == 0 then
        if voteBlock then
            HLR_Info("[LOBBY-STATUS] Car select BLOCKED — vote phase still active (%.1fs rem)",
                HLR_VOTE_PHASE_REMAINING)
        else
            selectedKey = ""
            HLR_Info("[LOBBY-STATUS] Car select OPENING — requesting fresh vehicle list")
            HLR_RefreshVehicleList()
            -- Car select opens when the response arrives (see net.Receive(NET_VEHICLE_LIST))
        end
    end
end)

------------------------------------------------------------
-- COMPUTE A GOOD CAMERA DISTANCE FROM MODEL BOUNDS
------------------------------------------------------------
local function GetModelCamDist(mdlPanel)
    -- DModelPanel renders an Entity internally via mdlPanel.Entity
    local ent = mdlPanel.Entity
    if not IsValid(ent) then return 120 end
    local mins = ent:OBBMins()
    local maxs = ent:OBBMaxs()
    local size = (maxs - mins):Length()
    -- Return camera distance so the model fills ~70% of the panel
    return math.max(size * 0.85, 60)
end

------------------------------------------------------------
-- OPEN MENU
------------------------------------------------------------
function HLR_OpenCarSelect()
    if IsValid(carSelectFrame) then carSelectFrame:Remove() end

    if #vehicleList == 0 then
        RequestVehicleList()
        HLR_HUD_ShowMessage("Loading vehicle list...", Color(200,200,100), 2)
    end

    local scrW, scrH = ScrW(), ScrH()
    local W  = math.min(720, scrW - 40)
    local H  = math.min(520, scrH - 40)

    carSelectFrame = vgui.Create("DFrame")
    carSelectFrame:SetTitle("")
    carSelectFrame:SetSize(W, H)
    carSelectFrame:Center()
    carSelectFrame:MakePopup()
    carSelectFrame:SetDeleteOnClose(true)

    carSelectFrame.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(12, 16, 12, 245))
        draw.RoundedBox(6, 0, 0, w, 26, Color(15, 110, 35, 255))
        draw.SimpleText("HL RALLY — SELECT VEHICLE", "DermaDefaultBold",
            w/2, 13, Color(180,255,180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local listW   = math.floor(W * 0.50)
    local previewX = listW + 8
    local previewW = W - previewX - 6

    ------------------------------------------------------------
    -- LEFT: Scrollable vehicle list
    ------------------------------------------------------------
    local scrollPanel = vgui.Create("DScrollPanel", carSelectFrame)
    scrollPanel:SetPos(4, 30)
    scrollPanel:SetSize(listW, H - 76)

    local function PopulateList()
        scrollPanel:Clear()
        if #vehicleList == 0 then
            local lbl = vgui.Create("DLabel", scrollPanel)
            lbl:Dock(TOP)
            lbl:SetHeight(40)
            lbl:SetText("  Waiting for server...")
            lbl:SetTextColor(Color(180,180,180))
            return
        end
        for _, vData in ipairs(vehicleList) do
            local vKey   = vData.key
            local vName  = vData.name
            local vModel = vData.model

            local entry = vgui.Create("DPanel", scrollPanel)
            entry:Dock(TOP)
            entry:SetHeight(46)
            entry:DockMargin(1,1,1,0)
            entry:SetMouseInputEnabled(true)
            entry:SetCursor("hand")

            entry.Paint = function(self, w, h)
                local sel  = (selectedKey == vKey)
                local hov  = self:IsHovered()
                local bg   = sel  and Color(18,80,18,230)
                          or hov  and Color(28,52,28,210)
                          or            Color(18,28,18,200)
                draw.RoundedBox(3, 0, 0, w, h, bg)
                if sel then
                    draw.RoundedBox(3, 0, 0, 4, h, Color(50,220,50))
                end
                draw.SimpleText(vName, "DermaDefaultBold",
                    12, 8, Color(220,255,220), TEXT_ALIGN_LEFT)
                draw.SimpleText(vKey, "DermaDefault",
                    12, 27, Color(100,150,100), TEXT_ALIGN_LEFT)
            end

            entry.OnMousePressed = function(self, btn)
                if btn ~= MOUSE_LEFT then return end
                selectedKey = vKey
                net.Start(NET_VEHICLE_SELECT)
                    net.WriteString(vKey)
                net.SendToServer()
                -- Update 3D preview
                if IsValid(carSelectFrame) and IsValid(carSelectFrame.mdlPanel) then
                    carSelectFrame.mdlPanel:SetModel(vModel ~= "" and vModel or "models/buggy.mdl")
                    -- Reset camera after model loads (next frame)
                    timer.Simple(0.05, function()
                        if IsValid(carSelectFrame) and IsValid(carSelectFrame.mdlPanel) then
                            local dist = GetModelCamDist(carSelectFrame.mdlPanel)
                            carSelectFrame.mdlPanel:SetCamPos(Vector(dist, 0, dist * 0.35))
                            carSelectFrame.mdlPanel:SetLookAt(Vector(0, 0, dist * 0.1))
                        end
                    end)
                end
                scrollPanel:InvalidateLayout()
            end
        end
    end

    PopulateList()

    -- Refresh
    local refreshBtn = vgui.Create("DButton", carSelectFrame)
    refreshBtn:SetText("↻ Refresh")
    refreshBtn:SetPos(4, H - 42)
    refreshBtn:SetSize(math.floor(listW / 2) - 3, 34)
    refreshBtn.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h,
            self:IsHovered() and Color(30,70,30) or Color(18,45,18))
        draw.SimpleText(self:GetText(), "DermaDefault",
            w/2, h/2, Color(180,255,180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    refreshBtn.DoClick = function()
        RequestVehicleList()
        HLR_HUD_ShowMessage("Refreshing...", Color(200,200,100), 1.5)
    end

    -- Ready button
    local readyBtn = vgui.Create("DButton", carSelectFrame)
    readyBtn:SetText("✓ Ready!")
    readyBtn:SetPos(math.floor(listW / 2) + 5, H - 42)
    readyBtn:SetSize(math.floor(listW / 2) - 3, 34)
    readyBtn.Paint = function(self, w, h)
        local canReady = selectedKey ~= ""
        local bg = canReady and (self:IsHovered() and Color(15,120,15) or Color(10,90,10))
                             or Color(30,30,30)
        draw.RoundedBox(4, 0, 0, w, h, bg)
        draw.SimpleText(self:GetText(), "DermaDefaultBold",
            w/2, h/2,
            canReady and Color(160,255,160) or Color(100,100,100),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    readyBtn.DoClick = function()
        if selectedKey == "" then
            HLR_HUD_ShowMessage("Pick a vehicle first!", Color(255,120,50), 2)
            return
        end
        -- Tell the server this player is ready
        net.Start(NET_READY)
        net.SendToServer()
        carSelectFrame:Close()
        HLR_HUD_ShowMessage("Ready! Waiting for race to start...", Color(100,255,100), 3)
    end

    ------------------------------------------------------------
    -- RIGHT: 3D preview
    ------------------------------------------------------------
    local previewBg = vgui.Create("DPanel", carSelectFrame)
    previewBg:SetPos(previewX, 30)
    previewBg:SetSize(previewW, H - 76)
    previewBg.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(8, 18, 8, 200))
        draw.SimpleText("PREVIEW", "DermaDefault",
            w/2, 5, Color(70,130,70), TEXT_ALIGN_CENTER)
    end

    local mdlPanel = vgui.Create("DModelPanel", previewBg)
    mdlPanel:SetPos(4, 18)
    mdlPanel:SetSize(previewW - 8, H - 76 - 24)

    -- Pick initial model
    local initModel = "models/buggy.mdl"
    if selectedKey ~= "" then
        for _, v in ipairs(vehicleList) do
            if v.key == selectedKey and v.model ~= "" then
                initModel = v.model
                break
            end
        end
    elseif #vehicleList > 0 and vehicleList[1].model ~= "" then
        initModel = vehicleList[1].model
    end
    mdlPanel:SetModel(initModel)

    -- Set camera AFTER entity exists (next frame)
    timer.Simple(0.05, function()
        if not IsValid(mdlPanel) then return end
        local dist = GetModelCamDist(mdlPanel)
        mdlPanel:SetCamPos(Vector(dist, 0, dist * 0.35))
        mdlPanel:SetLookAt(Vector(0, 0, dist * 0.1))
        mdlPanel:SetFOV(55)
    end)

    -- Auto-rotate
    mdlPanel.LayoutEntity = function(self, ent)
        ent:SetAngles(Angle(5, (CurTime() * 25) % 360, 0))
    end

    carSelectFrame.mdlPanel = mdlPanel

    -- Close button
    local closeBtn = vgui.Create("DButton", carSelectFrame)
    closeBtn:SetText("Close")
    closeBtn:SetPos(previewX, H - 42)
    closeBtn:SetSize(previewW, 34)
    closeBtn.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h,
            self:IsHovered() and Color(60,20,20) or Color(40,14,14))
        draw.SimpleText(self:GetText(), "DermaDefault",
            w/2, h/2, Color(220,160,160), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function() carSelectFrame:Close() end
end

------------------------------------------------------------
-- HOOKS
------------------------------------------------------------
hook.Add("PlayerButtonDown", "hlr_vehicleselect_key", function(ply, btn)
    if btn == KEY_F3 then HLR_OpenCarSelect() end
end)

concommand.Add("hlr_vehicleselect", function() HLR_OpenCarSelect() end)

-- NOTE: "hlr_vote_phase" net.Receive is handled in cl_categories.lua (included after this
-- file). It updates HLR_VOTE_PHASE_REMAINING and calls HLR_RefreshVehicleList() when
-- the vote phase ends. The NET_VEHICLE_LIST receiver above then opens car select.
