if not SERVER then return end

local function SendDiscord(msg)
    if not msg or msg == "" then
        print("[Discord] mensaje vacío, cancelado")
        return
    end

    --local payload = {
    --    content = "🟢 **Servidor GMod iniciado**\nMapa: " .. game.GetMap() .. "\nModo de juego: " .. engine.ActiveGamemode()
    --}

    local payload = {
        content = msg
    }

    if not payload then
        print("[Discord] error generando JSON")
        return
    end

    HTTP({
        url = "http://127.0.0.1:9001/webhook",
        method = "POST",
        body = util.TableToJSON(payload),

        headers = {
            ["Content-Type"] = "application/json"
        },

        success = function(code)
            print("[GMod] Relay OK", code)
        end,

        failed = function(err)
            print("[GMod] Relay FAIL", err)
        end
    })
end

-- =========================
-- EVENTOS DEL SERVIDOR
-- =========================

hook.Add("Initialize", "Discord_ServerStart", function()
    timer.Simple(3, function()
        local map = game.GetMap() or "desconocido"
        local gamemode = engine.ActiveGamemode() or "desconocido"

        SendDiscord(
            "🟢 **Servidor GMod iniciado**\n" ..
            "Mapa: `" .. map .. "`\n" ..
            "Modo de juego: `" .. gamemode .. "`"
        )
    end)
end)

hook.Add("ShutDown", "Discord_ServerStop", function()
    SendDiscord("🔴 **Servidor GMod detenido**")
end)
