# PointShop2 Achievements — guía para Claude

Módulo de logros (achievements) para [[../pointshop2/CLAUDE.md|PointShop2]], por **Phoenixf129**, **hecho a medida para este servidor** (no es addon oficial de Kamshak): casi todos los logros de TTT y los de "blacklist" están escritos/editados específicamente para esta comunidad (ver git log: commits "Actualizar roundsXXtraitor/detective.lua" uno por uno, y el módulo `stopitslender2` agregado junto a este). Usa los patrones de LibK (`class`, `DatabaseModel`) igual que PointShop2 — ver ese CLAUDE.md si hace falta contexto de esos patrones.

## Estructura

```
lua/ps2/modules/ach_integration/      # Módulo de PointShop2 (sh_module.lua + Pointshop2.RegisterModule)
  sh_achievementsloader.lua            # Motor: carga cada .lua de lua/ps2_achievements/** en un entorno aislado
                                         # que expone `ACHIEVEMENT` como global, y lo guarda en Ps2Achievements.Achievements[id]
  sh_model_achievements.lua            # DatabaseModel: tabla `ps2_achievements` (ownerId, filename, count)
  sv_achievements.lua                  # Lógica de progreso/recompensa: meta:UpdateAchievement, BroadcastAchievement, LoadAchievements
  sh_propernames.lua                   # Ps2Achievements.CategoryNames: nombre bonito por carpeta/categoría (mostrado en el menú)
  cl_*.lua                             # UI: panel de logros, configurador, botón de reset

lua/ps2_achievements/<categoria>/<archivo>.lua   # UN LOGRO POR ARCHIVO. El ID interno es "<categoria>_<archivo sin .lua>".
  pointshop2/    # Logros relacionados a comprar/equipar items de la tienda
  ttt/           # Logros de Trouble in Terrorist Town (rondas como traidor/detective, C4, etc.)
  deathrun/      # Logros de Deathrun
  blacklist/     # Logros privados "matar a <persona específica>" — ver sección abajo
```

## Esquema de un logro (`ACHIEVEMENT`)

```lua
ACHIEVEMENT = {}
ACHIEVEMENT.Name = "Nombre visible"
ACHIEVEMENT.Description = "Texto descriptivo"
ACHIEVEMENT.Icon = "archivo.png"              -- relativo a materials/achievements/ (opcional, comentar si no hay ícono)
ACHIEVEMENT.Min = 0                            -- progreso inicial
ACHIEVEMENT.Max = 1                            -- progreso necesario para completarlo (>1 = logro "acumulativo")
ACHIEVEMENT.Gamemode = {}                      -- {} = todos los gamemodes; o {"terrortown"}, {"deathrun"}, etc.
ACHIEVEMENT.TTTDelay = false                   -- true = no notificar hasta TTTRoundEnd (para no delatar al traidor/detective a mitad de ronda)
ACHIEVEMENT.Reward = nil                       -- nil, o { points = { points = N } }, o { items = {"Nombre exacto del item"} }

ACHIEVEMENT.Initialize = function()
    -- Solo corre en server, y solo si pasó el filtro de Gamemode.
    -- Patrón: enganchar un hook del gamemode/PS2 y llamar ply:UpdateAchievement(Ps2Achievements:GetByName(ACHIEVEMENT.Name), cantidad)
    hook.Add("AlgunHook", "Ps2Ach." .. ACHIEVEMENT.Name, function(ply, ...)
        ply:UpdateAchievement(Ps2Achievements:GetByName(ACHIEVEMENT.Name), 1)
    end)
end
```

**Para agregar un logro nuevo**: crear un archivo en la categoría correspondiente (o una carpeta nueva = categoría nueva, agregar su nombre bonito en `sh_propernames.lua`) copiando este esquema. No hay que registrar el archivo en ningún índice — `sh_achievementsloader.lua` escanea `lua/ps2_achievements/**` recursivamente al cargar (`LibK.InitPostEntityPromise`) y en `hook.Add("OnReloaded", ...)`.

### Logros "master" (uno por categoría)

`pointshop2/master.lua`, `ttt/master.lua`, `blacklist/master.lua`: se enganchan al hook `PS2_AchievementEarn` y suman progreso cada vez que se completa OTRO logro de su misma `Category`, hasta `Max` = cantidad de logros de esa categoría. **Si se agrega o quita un logro de una categoría con `master.lua`, hay que actualizar el `Max` de ese `master.lua` a mano** — no se recalcula solo.

### Categoría `blacklist` — logros con SteamID hardcodeado

`killbastiman.lua`, `killgalaxy.lua`, `killjunior.lua`, `killloading.lua`, `killpale.lua`, `killremenix.lua`: cada uno define una constante local `TARGET_STEAMID` y se completa cuando ese jugador específico muere a manos de otro (`PlayerDeath`). Son logros privados/in-joke de la comunidad (premian items específicos por nombre vía `Reward.items`). Si cambia el SteamID de alguna de estas personas, hay que editar el archivo a mano — no hay ningún lugar central donde estén listados estos SteamIDs.

## Flujo de progreso y recompensa (`sv_achievements.lua`)

- `ply.AchievementData[fileName]` = progreso actual (en memoria, cargado de la tabla `ps2_achievements` por `ownerId` = `kPlayerId` de LibK/PointShop2).
- `meta:UpdateAchievement(ach, amount)`: suma progreso, persiste con `SaveAchievement` (upsert), y si llega a `Max` llama `BroadcastAchievement`.
- `BroadcastAchievement`: aplica la recompensa (`PS2_AddStandardPoints` para puntos; para items, si el inventario está lleno o `ForceItemToPoints == true` —está hardcodeado en `true`— convierte el item a su precio de venta en puntos en vez de darlo directo) y dispara `hook.Run("PS2_AchievementEarn", ply, fileName)` (lo que alimenta a los `master.lua`).
- Si `TTTDelay`, el aviso se encola en `DelayForTTT` y se dispara recién en `TTTRoundEnd`, para no delatar a nadie a mitad de ronda en TTT.
- Ya tiene un fix local en el cálculo de conversión de item→puntos: verifica que `buyPrice.points` no sea `nil` antes de operar (items premium no tienen precio en puntos normales) — no quitar ese guard.
- `Achievement_ResetAll` (net, requiere permiso `pointshop2 reset`) trunca la tabla completa y fuerza `changelevel` a los 5s para limpiar el estado en memoria de todos los jugadores conectados.

## Notas

- `ForceItemToPoints = true` en `sv_achievements.lua` significa que **actualmente ningún logro entrega items directos** — siempre se convierten a puntos. Si se quiere que un logro dé un item de verdad, hay que cambiar esa constante (afecta a todos los logros con `Reward.items`, no solo uno).
- Los íconos están en `materials/achievements/*.png` y se registran para descarga con `LibK.addContentFolder("materials/achievements")` en `sv_achievements.lua`.
