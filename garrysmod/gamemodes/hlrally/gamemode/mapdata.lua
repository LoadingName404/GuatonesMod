-- HL Rally - mapdata.lua (SERVER only)
-- Reads and spawns track entities from a .txt file in content/maps/
-- Inspired by TTT's weapon/spawn override system (de_dust2_ttt.txt format)
--
-- File location: garrysmod/gamemodes/hlrally/content/maps/<mapname>_hlr.txt
-- or fallback:   garrysmod/gamemodes/hlrally/content/maps/<mapname>.txt
--
-- PARSED ENTITY TYPES:
--   hlr_checkpoint   x y z  ax ay az   [halfwidth]
--   hlr_startline    x y z  ax ay az   [reverse]
--   hlr_waypoint     x y z  ax ay az
--   setting:         key  value

HLR_MapData = {}

-- All spawned map-data entities, kept for cleanup on map reload
local spawnedEntities = {}

------------------------------------------------------------
-- INTERNAL HELPERS
------------------------------------------------------------

local function trim(s)
    return s:match("^%s*(.-)%s*$")
end

-- Parse "x y z" or "x y z" strings into a Vector
local function parseVec(xs, ys, zs)
    local x = tonumber(xs) or 0
    local y = tonumber(ys) or 0
    local z = tonumber(zs) or 0
    return Vector(x, y, z)
end

-- Parse "ax ay az" strings into an Angle
local function parseAng(ax, ay, az)
    local p = tonumber(ax) or 0
    local y = tonumber(ay) or 0
    local r = tonumber(az) or 0
    return Angle(p, y, r)
end

------------------------------------------------------------
-- CLEANUP
-- Remove all entities that were spawned by a previous mapdata load
------------------------------------------------------------
local function CleanupMapEntities()
    local count = 0
    for _, ent in ipairs(spawnedEntities) do
        if IsValid(ent) then
            ent:Remove()
            count = count + 1
        end
    end
    spawnedEntities = {}
    HLR_Info("MapData: cleaned up %d previous entities", count)
end

------------------------------------------------------------
-- SPAWN HELPERS
-- Each spawns the appropriate custom entity and returns it
------------------------------------------------------------

local function SpawnCheckpoint(pos, ang, index, width)
    local ent = ents.Create("hlr_checkpoint")
    if not IsValid(ent) then
        HLR_Info("MapData: FAILED to create hlr_checkpoint (entity not registered?)")
        return nil
    end
    ent:SetPos(pos)
    ent:SetAngles(ang)
    ent.CheckpointIndex = index
    ent.Width           = width or 300
    ent:Spawn()
    ent:SetNWInt("cp_index",   index)
    ent:SetNWFloat("cp_width", ent.Width)
    table.insert(spawnedEntities, ent)
    HLR_Verbose("MapData: spawned hlr_checkpoint #%d at %s (width=%d)", index, tostring(pos), ent.Width)
    return ent
end

local function SpawnStartLine(pos, ang, isReverse)
    local ent = ents.Create("hlr_startline")
    if not IsValid(ent) then
        HLR_Info("MapData: FAILED to create hlr_startline")
        return nil
    end
    ent:SetPos(pos)
    ent:SetAngles(ang)
    ent.IsReverse = isReverse or false
    ent:Spawn()
    table.insert(spawnedEntities, ent)
    HLR_Verbose("MapData: spawned hlr_startline at %s (reverse=%s)", tostring(pos), tostring(ent.IsReverse))
    return ent
end

local function SpawnWaypoint(pos, ang, index)
    local ent = ents.Create("hlr_waypoint")
    if not IsValid(ent) then
        HLR_Info("MapData: FAILED to create hlr_waypoint")
        return nil
    end
    ent:SetPos(pos)
    ent:SetAngles(ang)
    ent.WaypointIndex = index
    ent:Spawn()
    ent:SetNWInt("wp_index", index)
    table.insert(spawnedEntities, ent)
    HLR_Verbose("MapData: spawned hlr_waypoint #%d at %s", index, tostring(pos))
    return ent
end

local playerSpawnCount = 0
local function SpawnPlayerSpawn(pos, ang)
    local ent = ents.Create("hlr_playerspawn")
    if not IsValid(ent) then
        -- Fallback if entity doesn't exist yet (shouldn't happen)
        HLR_Info("MapData: WARNING hlr_playerspawn entity not found, skipping spawn")
        return nil
    end
    ent:SetPos(pos)
    ent:SetAngles(ang)
    ent.SpawnIndex = playerSpawnCount
    playerSpawnCount = playerSpawnCount + 1
    ent:Spawn()
    table.insert(spawnedEntities, ent)
    HLR_Verbose("MapData: spawned player spawn at %s", tostring(pos))
    return ent
end

------------------------------------------------------------
-- LINE PARSER
-- Returns: type, pos, ang, extra fields table
-- Returns nil for blank/comment lines and setting: lines (handled separately)
------------------------------------------------------------
local function ParseLine(line, lineNum)
    -- Strip comments (# at start after optional whitespace)
    line = line:match("^([^#]*)") or ""
    line = trim(line)
    if line == "" then return nil end

    -- setting: key value  (no position data)
    if line:match("^setting:") then
        local key, val = line:match("^setting:%s+(%S+)%s+(%S+)")
        if key then
            return "setting", nil, nil, {key = key, value = val}
        end
        -- setting with just a key and no value
        key = line:match("^setting:%s+(%S+)")
        if key then
            return "setting", nil, nil, {key = key, value = "1"}
        end
        HLR_Info("MapData: malformed setting line %d: %s", lineNum, line)
        return nil
    end

    -- Split line into tokens
    local tokens = {}
    for tok in line:gmatch("%S+") do
        table.insert(tokens, tok)
    end

    -- Minimum: entitytype x y z ax ay az  = 7 tokens
    if #tokens < 7 then
        HLR_Info("MapData: skipping short line %d (%d tokens): %s", lineNum, #tokens, line)
        return nil
    end

    local entType = tokens[1]
    local pos = parseVec(tokens[2], tokens[3], tokens[4])
    local ang = parseAng(tokens[5], tokens[6], tokens[7])

    -- Extra token(s) after the 7 standard ones
    local extra = {}
    for i = 8, #tokens do
        table.insert(extra, tokens[i])
    end

    return entType, pos, ang, extra
end

------------------------------------------------------------
-- MAIN LOAD FUNCTION
-- mapName: the map name WITHOUT extension (game.GetMap() return value)
-- Returns: settings table, counts table  (or nil, errMsg on failure)
------------------------------------------------------------
function HLR_MapData.Load(mapName)
    CleanupMapEntities()
    playerSpawnCount = 0  -- reset grid slot counter

    -- Build candidate file paths (tries _hlr suffix first, then plain mapname)
    local basePath = "gamemodes/hlrally/content/maps/"
    local candidates = {
        basePath .. mapName .. "_hlr.txt",
        basePath .. mapName .. ".txt",
    }

    local filePath = nil
    for _, p in ipairs(candidates) do
        if file.Exists(p, "GAME") then
            filePath = p
            break
        end
    end

    if not filePath then
        HLR_Info("MapData: no data file found for map '%s'", mapName)
        HLR_Info("MapData: tried: %s", table.concat(candidates, ", "))
        return nil, "no mapdata file"
    end

    HLR_Info("MapData: loading '%s'", filePath)

    local contents = file.Read(filePath, "GAME")
    if not contents then
        HLR_Info("MapData: could not read file '%s'", filePath)
        return nil, "file read error"
    end

    -- Normalise line endings
    contents = contents:gsub("\r\n", "\n"):gsub("\r", "\n")

    -- Parse settings and collect entity definitions first (two-pass)
    local settings      = {}
    local entityDefs    = {}   -- {entType, pos, ang, extra}
    local lineNum       = 0

    for line in (contents .. "\n"):gmatch("([^\n]*)\n") do
        lineNum = lineNum + 1
        local entType, pos, ang, extra = ParseLine(line, lineNum)
        if entType == "setting" then
            settings[extra.key] = extra.value
            HLR_Verbose("MapData: setting %s = %s", extra.key, extra.value)
        elseif entType ~= nil then
            table.insert(entityDefs, {entType = entType, pos = pos, ang = ang, extra = extra})
        end
    end

    HLR_Info("MapData: parsed %d entity definitions, %d settings", #entityDefs, table.Count(settings))

    -- Auto-index counters per type
    local cpCounter    = 0
    local wpCounter    = 0
    local spawnCounter = 0

    local counts = {
        checkpoint  = 0,
        startline   = 0,
        waypoint    = 0,
        playerspawn = 0,
        unknown     = 0,
    }

    -- Second pass: spawn entities
    for _, def in ipairs(entityDefs) do
        local t = def.entType

        if t == "hlr_checkpoint" then
            -- extra[1] = half-width of the gate in units (default 300)
            local width = tonumber(def.extra[1]) or 300
            SpawnCheckpoint(def.pos, def.ang, cpCounter, width)
            cpCounter = cpCounter + 1
            counts.checkpoint = counts.checkpoint + 1

        elseif t == "hlr_startline" then
            -- extra[1] = optional "reverse" flag (1/0/true/false)
            local rev = (def.extra[1] == "1" or def.extra[1] == "true")
            SpawnStartLine(def.pos, def.ang, rev)
            counts.startline = counts.startline + 1

        elseif t == "hlr_waypoint" then
            SpawnWaypoint(def.pos, def.ang, wpCounter)
            wpCounter = wpCounter + 1
            counts.waypoint = counts.waypoint + 1

        elseif t == "hlr_playerspawn" or t == "ttt_playerspawn" then
            -- Accept ttt_playerspawn format for easy conversion from TTT files
            SpawnPlayerSpawn(def.pos, def.ang)
            spawnCounter = spawnCounter + 1
            counts.playerspawn = counts.playerspawn + 1

        else
            HLR_Verbose("MapData: unknown entity type '%s' (ignored)", t)
            counts.unknown = counts.unknown + 1
        end
    end

    HLR_Info("MapData: spawned — checkpoints:%d  startlines:%d  waypoints:%d  spawns:%d  (ignored:%d)",
        counts.checkpoint, counts.startline, counts.waypoint, counts.playerspawn, counts.unknown)

    return settings, counts
end

------------------------------------------------------------
-- RELOAD COMMAND (admin / debug)
------------------------------------------------------------
concommand.Add("hlr_reloadmap", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("[HLRally] Admin only.")
        return
    end
    HLR_Info("MapData: forced reload by %s", IsValid(ply) and ply:Nick() or "server")
    local settings, counts = HLR_MapData.Load(game.GetMap())
    if settings then
        -- Re-apply settings
        HLR_MapData.ApplySettings(settings)
        HLR_ResetRace()
        if IsValid(ply) then
            ply:ChatPrint(string.format("[HLRally] Reloaded: %d CPs, %d waypoints",
                counts.checkpoint, counts.waypoint))
        end
    else
        if IsValid(ply) then
            ply:ChatPrint("[HLRally] No mapdata file found for this map.")
        end
    end
end)

------------------------------------------------------------
-- APPLY SETTINGS
-- Called after loading to configure the race from settings: lines
------------------------------------------------------------
function HLR_MapData.ApplySettings(settings)
    if not settings then return end

    if settings["laps"] then
        local n = tonumber(settings["laps"])
        if n then
            RunConsoleCommand("hlr_laps", tostring(math.floor(n)))
            HLR_Info("MapData: set hlr_laps = %d", math.floor(n))
        end
    end

    if settings["startdelay"] then
        local n = tonumber(settings["startdelay"])
        if n then
            RunConsoleCommand("hlr_startdelay", tostring(math.floor(n)))
            HLR_Info("MapData: set hlr_startdelay = %d", math.floor(n))
        end
    end

    if settings["maxspeed"] then
        local n = tonumber(settings["maxspeed"])
        if n then
            RunConsoleCommand("hlr_maxspeed", tostring(math.floor(n)))
            HLR_Info("MapData: set hlr_maxspeed = %d", math.floor(n))
        end
    end

    if settings["wrongway"] then
        RunConsoleCommand("hlr_wrongway", settings["wrongway"])
        HLR_Info("MapData: set hlr_wrongway = %s", settings["wrongway"])
    end

    if settings["reverse"] then
        -- Handled per-entity by IsReverse flag on startline
        HLR_Info("MapData: race direction = reverse")
    end
end

------------------------------------------------------------
-- UTILITY: list available map files (debug)
------------------------------------------------------------
concommand.Add("hlr_listmaps", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then return end
    local files, _ = file.Find("gamemodes/hlrally/content/maps/*.txt", "GAME")
    local out = "[HLRally] Available map data files:\n"
    if files and #files > 0 then
        for _, f in ipairs(files) do
            out = out .. "  - " .. f .. "\n"
        end
    else
        out = out .. "  (none found)\n"
    end
    print(out)
    if IsValid(ply) then ply:ChatPrint(out) end
end)
