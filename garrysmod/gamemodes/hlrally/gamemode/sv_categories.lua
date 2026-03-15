-- HL Rally - sv_categories.lua
-- GLOBAL category vote system.
--
-- Flow:
--   1. Categories loaded from content/categories/*.txt on startup.
--   2. During PODIUM/WAITING: players vote with the HUD vote panel.
--   3. HLR_ResolveVote() called at race reset → sets HLR_ActiveCategory globally.
--   4. Car select opens filtered by HLR_ActiveCategory for ALL players.
--
-- Category file format:
--   name:     Monoplaza
--   category: Formula          ← partial match vs simfphys vData.Category (repeatable)
--   vehicle:  sim_fphys_key    ← always include this key (repeatable)

util.AddNetworkString("hlr_cast_vote")   -- client → server: vote for a category name
util.AddNetworkString("hlr_vote_state")  -- server → clients: tally + active category

------------------------------------------------------------
-- DATA
------------------------------------------------------------
HLR_Categories     = {}   -- array of { name, filters={}, vehicles={} }
HLR_ActiveCategory = nil  -- global active category (nil = all vehicles)
HLR_CategoryVotes  = {}   -- [ply] = category table ref

------------------------------------------------------------
-- LOADING
------------------------------------------------------------
local function ParseCategoryFile(path)
    local contents = file.Read(path, "GAME")
    if not contents then return nil end

    local cat = {
        name    = path:match("([^/\\]+)%.txt$") or path,
        filters = {},
        vehicles = {},
    }

    for line in (contents .. "\n"):gmatch("([^\n]*)\n") do
        line = line:match("^%s*(.-)%s*$")
        if line == "" or line:sub(1,1) == "#" then continue end

        local key, val = line:match("^([%w_]+):%s*(.+)$")
        if not key then continue end

        if     key == "name"     then cat.name = val
        elseif key == "category" then table.insert(cat.filters,  val:lower())
        elseif key == "vehicle"  then table.insert(cat.vehicles, val)
        end
    end

    if cat.name == "" then return nil end
    return cat
end

function HLR_LoadCategories()
    HLR_Categories = {}

    local files = file.Find("gamemodes/hlrally/content/categories/*.txt", "GAME")
    if not files or #files == 0 then
        HLR_Info("[CATEGORY] No category files found in content/categories/")
        return
    end

    for _, fname in ipairs(files) do
        local path = "gamemodes/hlrally/content/categories/" .. fname
        local cat  = ParseCategoryFile(path)
        if cat then
            table.insert(HLR_Categories, cat)
            HLR_Info("[CATEGORY] Loaded '%s' (%d vehicles, %d filters)", cat.name, #cat.vehicles, #cat.filters)
        end
    end

    table.sort(HLR_Categories, function(a, b) return a.name < b.name end)
    HLR_Info("[CATEGORY] %d categories loaded total", #HLR_Categories)
end

hook.Add("InitPostEntity", "hlr_LoadCategories", function()
    HLR_LoadCategories()
end)

concommand.Add("hlr_reloadcategories", function(ply)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("[HLRally] Admin only.")
        return
    end
    HLR_LoadCategories()
    HLR_BroadcastVoteState()
    local msg = string.format("[HLRally] Reloaded %d categories.", #HLR_Categories)
    print(msg)
    if IsValid(ply) then ply:ChatPrint(msg) end
end)

------------------------------------------------------------
-- BROADCAST: send vote tally + active category to all clients
-- Per-player: also includes that player's own vote name.
------------------------------------------------------------
function HLR_BroadcastVoteState()
    -- Count votes (skip disconnected players)
    local counts = {}
    for _, cat in ipairs(HLR_Categories) do counts[cat.name] = 0 end
    for ply, cat in pairs(HLR_CategoryVotes) do
        if IsValid(ply) then
            counts[cat.name] = (counts[cat.name] or 0) + 1
        end
    end

    local activeName = HLR_ActiveCategory and HLR_ActiveCategory.name or ""

    for _, ply in ipairs(player.GetAll()) do
        local myVote = (HLR_CategoryVotes[ply] and HLR_CategoryVotes[ply].name) or ""
        net.Start("hlr_vote_state")
            net.WriteString(activeName)
            net.WriteUInt(#HLR_Categories, 8)
            for _, cat in ipairs(HLR_Categories) do
                net.WriteString(cat.name)
                net.WriteUInt(counts[cat.name] or 0, 8)
            end
            net.WriteString(myVote)
        net.Send(ply)
    end
end

-- Also send to a single newly-joined player
local function SendVoteStateTo(ply)
    if not IsValid(ply) then return end
    local counts = {}
    for _, cat in ipairs(HLR_Categories) do counts[cat.name] = 0 end
    for p, cat in pairs(HLR_CategoryVotes) do
        if IsValid(p) then counts[cat.name] = (counts[cat.name] or 0) + 1 end
    end

    local myVote = (HLR_CategoryVotes[ply] and HLR_CategoryVotes[ply].name) or ""
    net.Start("hlr_vote_state")
        net.WriteString(HLR_ActiveCategory and HLR_ActiveCategory.name or "")
        net.WriteUInt(#HLR_Categories, 8)
        for _, cat in ipairs(HLR_Categories) do
            net.WriteString(cat.name)
            net.WriteUInt(counts[cat.name] or 0, 8)
        end
        net.WriteString(myVote)
    net.Send(ply)
end

hook.Add("PlayerInitialSpawn", "hlr_VoteStateOnJoin", function(ply)
    timer.Simple(2, function()
        if IsValid(ply) then SendVoteStateTo(ply) end
    end)
end)

------------------------------------------------------------
-- CLIENT → SERVER: cast a vote
------------------------------------------------------------
net.Receive("hlr_cast_vote", function(len, ply)
    local catName = net.ReadString()

    -- Empty string = clear vote (vote for "All")
    if catName == "" then
        HLR_CategoryVotes[ply] = nil
        HLR_Info("[VOTE] %s cleared their vote (All Vehicles)", ply:Nick())
        HLR_BroadcastVoteState()
        return
    end

    -- Find category
    local found = nil
    for _, cat in ipairs(HLR_Categories) do
        if cat.name == catName then found = cat; break end
    end

    if not found then
        HLR_Info("[VOTE] %s voted for unknown category '%s'", ply:Nick(), catName)
        return
    end

    local prev = HLR_CategoryVotes[ply]
    HLR_CategoryVotes[ply] = found

    if prev ~= found then
        HLR_Info("[VOTE] %s voted for '%s'", ply:Nick(), found.name)
    end

    HLR_BroadcastVoteState()
end)

-- Clean up when a player disconnects
hook.Add("PlayerDisconnected", "hlr_VoteCleanup", function(ply)
    if HLR_CategoryVotes[ply] then
        HLR_CategoryVotes[ply] = nil
        timer.Simple(0.1, function() HLR_BroadcastVoteState() end)
    end
end)

------------------------------------------------------------
-- RESOLVE VOTE (called from HLR_ResetRace)
------------------------------------------------------------
function HLR_ResolveVote()
    -- Log vote state at resolution time
    print("[HLR-CAT-FIX] HLR_ResolveVote called:")
    local voteCount = 0
    for ply, cat in pairs(HLR_CategoryVotes) do
        if IsValid(ply) then
            print(string.format("  vote: %s → '%s'", ply:Nick(), cat.name))
            voteCount = voteCount + 1
        end
    end
    if voteCount == 0 then print("  (no votes cast)") end

    if #HLR_Categories == 0 then
        HLR_ActiveCategory = nil
        return
    end

    -- Count valid votes
    local counts = {}
    for _, cat in ipairs(HLR_Categories) do counts[cat] = 0 end
    local total = 0
    for ply, cat in pairs(HLR_CategoryVotes) do
        if IsValid(ply) then
            counts[cat] = (counts[cat] or 0) + 1
            total = total + 1
        end
    end

    if total == 0 then
        -- Keep previous category if no new votes were cast, or clear it
        HLR_Info("[VOTE] No votes — keeping previous category: %s",
            HLR_ActiveCategory and HLR_ActiveCategory.name or "none")
    else
        -- Find winner(s)
        local best = 0
        for _, n in pairs(counts) do if n > best then best = n end end

        local winners = {}
        for cat, n in pairs(counts) do
            if n == best then table.insert(winners, cat) end
        end

        HLR_ActiveCategory = winners[math.random(#winners)]
        HLR_Info("[VOTE] '%s' wins (%d/%d votes)%s",
            HLR_ActiveCategory.name, best, total,
            #winners > 1 and " (tie-break random)" or "")
    end

    print(string.format("[HLR-CAT-FIX] HLR_ResolveVote result: ActiveCategory='%s'",
        HLR_ActiveCategory and HLR_ActiveCategory.name or "nil (all vehicles)"))

    HLR_CategoryVotes = {}
    HLR_BroadcastVoteState()
end

------------------------------------------------------------
-- VEHICLE FILTERING (global — applies to ALL players equally)
------------------------------------------------------------
function HLR_FilterVehiclesByCategory(vlist)
    local cat = HLR_ActiveCategory
    if not cat then return vlist end

    local sfList = list.Get("simfphys_vehicles") or {}

    -- Explicit-key set
    local keySet = {}
    for _, k in ipairs(cat.vehicles) do keySet[k] = true end

    local filtered = {}
    for _, entry in ipairs(vlist) do
        -- 1. Explicit key match
        if keySet[entry.key] then
            table.insert(filtered, entry)
        -- 2. simfphys Category field partial match
        elseif #cat.filters > 0 then
            local vData = sfList[entry.key]
            if vData and vData.Category then
                local lcat = vData.Category:lower()
                for _, f in ipairs(cat.filters) do
                    if lcat:find(f, 1, true) then
                        table.insert(filtered, entry)
                        break
                    end
                end
            end
        end
    end

    if #filtered == 0 then
        HLR_Info("[CATEGORY] Filter '%s' matched 0 vehicles — falling back to all", cat.name)
        return vlist
    end

    HLR_Info("[CATEGORY] Filter '%s': %d/%d vehicles", cat.name, #filtered, #vlist)
    return filtered
end

-- Debug command
concommand.Add("hlr_catdebug", function(ply)
    local function P(s) print(s); if IsValid(ply) then ply:ChatPrint(s) end end
    P("=== HLR Category Vote Debug ===")
    P(string.format("  Categories loaded: %d", #HLR_Categories))
    for i, cat in ipairs(HLR_Categories) do
        P(string.format("  [%d] '%s'  vehicles={%s}  filters={%s}",
            i, cat.name, table.concat(cat.vehicles, ","), table.concat(cat.filters, ",")))
    end
    P(string.format("  Active category: %s", HLR_ActiveCategory and HLR_ActiveCategory.name or "none (all vehicles)"))
    P("  --- Votes ---")
    for p, cat in pairs(HLR_CategoryVotes) do
        if IsValid(p) then
            P(string.format("    %s → '%s'", p:Nick(), cat.name))
        end
    end
    P("===============================")
end)
