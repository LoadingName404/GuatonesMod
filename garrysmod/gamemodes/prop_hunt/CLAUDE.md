# Prop Hunt (Enhanced) — guía para Claude

Es **"Prop Hunt: Enhanced" (PHE)**, no el Prop Hunt clásico — se nota en los nombres internos (`PHE`, `sh_phe_*.lua`, materiales en `prophunt_enhanced/`, enlaces a `prophuntenhanced.xyz`). 372 archivos. Hereda de [[../fretta/CLAUDE.md|fretta]] vía `DeriveGamemode("fretta")` en `gamemode/sh_init.lua:52` (pese a que `prop_hunt.txt` declara `"base" "base"` — ver advertencia en el CLAUDE.md de fretta). Cambios locales moderados (9 commits): sonidos nuevos, ajustes de taunts adicionales (`sh_phe_additional_taunts.lua`), remoción de uso de BO3 (movimiento estilo Black Ops 3) del server.cfg, refactor de voice chat compartido entre varios gamemodes.

## ⚠️ Trae su propio MapVote completo — coexiste con el addon `mapvote`

PHE incluye un sistema de votación de mapas **íntegro y separado**, bajo `gamemode/mapvote/` (`sv_mapvote.lua`, `cl_mapvote.lua`, `rtv.lua` — créditos originales a [tyrantelf/gmod-mapvote](https://github.com/tyrantelf/gmod-mapvote), adaptado por PHE) + su propio módulo ULX (`gamemode/ulx/modules/sh/sh_phe_mapvote.lua`), todos cargados sin condición desde `sh_init.lua`. Usa el global **`MapVote`** (mayúscula, sin prefijo) y convars `mv_*` (`mv_maplimit`, etc.) — **completamente distinto** del addon [[../../addons/mapvote/CLAUDE.md|MapVote]] de este servidor, que usa el global `PMapVote` y convars `mapvote_*`.

**Ambos sistemas están instalados y pueden estar activos a la vez cuando el gamemode es `prop_hunt`** — no hay nada que los desactive mutuamente. Si hay un bug de votación de mapa específicamente en Prop Hunt (doble panel, RTV que no coincide, etc.), **lo primero es determinar cuál de los dos `MapVote`/`PMapVote` está respondiendo** antes de tocar cualquiera de los dos. Si se quiere usar solo el addon central, hay que desactivar la carga de `gamemode/mapvote/` + `ulx/modules/sh/sh_phe_mapvote.lua` en `sh_init.lua` a propósito.

## Estructura

```
gamemode/
  init.lua (931 líneas) / sh_init.lua / sh_config.lua / sh_convars.lua / sh_player.lua
  sh_plugins.lua      # Sistema de plugins de PHE: list.Get("PHE.Plugins") — addons de terceros pueden
                        # registrarse en esa lista para aparecer en el panel de plugins del menú (F1-like)
  sh_drive_prop.lua    # Lógica de "manejar" el prop (movimiento como vehículo en vez de jugador)
  sv_admin.lua         # Verificación de admin propia de PHE (PHE.SVAdmins + IsAdmin()) para sus net
                        # messages — kickea directo a quien intente llamarlas sin permiso
  player_class/class_prop.lua, class_hunter.lua   # Las 2 clases de Fretta para este gamemode
  config/sh_init.lua, sh_phe_additional_taunts.lua, server/sv_*_config.lua   # Config exclusiva de PHE
  mapvote/, ulx/modules/sh/sh_phe_mapvote.lua      # Ver advertencia arriba
  lang/<idioma>.lua    # 7 idiomas
entities/entities/ph_devilball/, ph_luckyball/      # Pickups especiales (bola endemoniada / de la suerte)
entities/weapons/wlv_bren/                          # Arma especial del Hunter
```

## Convención al modificar

- Para agregar un taunt/sonido nuevo: `gamemode/config/sh_phe_additional_taunts.lua` es el punto de extensión que el propio servidor ya usa (varios commits solo tocan este archivo) — seguir el mismo patrón.
- Para un plugin/addon de terceros que quiera integrarse con el menú de PHE: registrar en `list.Set("PHE.Plugins", nombre, {...})` (consumido por `sh_plugins.lua`), no parchear el menú directamente.
- No tocar `gamemode/mapvote/` asumiendo que es el `mapvote` central del servidor — son sistemas distintos (ver advertencia arriba).
