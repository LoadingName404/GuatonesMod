if SERVER then

    local DATA_FOLDER = "ttt_karma_bans"

    if not file.Exists(DATA_FOLDER, "DATA") then
        file.CreateDir(DATA_FOLDER)
    end

    local function GetBanCount(steamid64)

        local path = DATA_FOLDER .. "/" .. steamid64 .. ".txt"

        if not file.Exists(path, "DATA") then
            return 0
        end

        local count = tonumber(file.Read(path, "DATA") or "0") or 0
        return count

    end

    local function SetBanCount(steamid64, count)

        local path = DATA_FOLDER .. "/" .. steamid64 .. ".txt"
        file.Write(path, tostring(count))

    end

    local function GetBanLength(count)

        -- base 15 minutos
        local base = 15

        -- escala exponencial
        return base * (2 ^ count)

    end

    hook.Add("TTTKarmaLow", "ProgressiveKarmaBan", function(ply)

        if not IsValid(ply) then return end

        local steamid64 = ply:SteamID64()
        if not steamid64 then return end

        local count = GetBanCount(steamid64)

        count = count + 1

        SetBanCount(steamid64, count)

        local length = GetBanLength(count - 1)

        print("[TTT Karma Ban] Player:", ply:Nick())
        print("[TTT Karma Ban] Ban count:", count)
        print("[TTT Karma Ban] Ban length:", length, "minutes")

        ply:KickBan(length, "Low karma (Ban #" .. count .. ")")

        return true

    end)

end
