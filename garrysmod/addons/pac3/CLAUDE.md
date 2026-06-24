# PAC3 — guía para Claude

PAC3 (Player Appearance Customizer 3) por **CapsAdmin** — addon de terceros, upstream activo en [github.com/CapsAdmin/pac3](https://github.com/CapsAdmin/pac3). A diferencia de d3bot/ActMod/libk/mapvote, **este addon no tiene parches ni README propios en este repo** — es vanilla upstream (`git log` solo muestra commits genéricos de mantenimiento del servidor, ninguno específico de PAC3). Tratarlo como dependencia de terceros: si hay que cambiar algo, preferir convars/hooks/configuración expuesta antes que editar archivos del core, y documentar cualquier parche local nuevo en este archivo.

PAC3 deja un avatar/outfit completamente personalizable por el jugador (props, huesos, materiales, sonidos, partículas, lógica con eventos/proxies) montado sobre el modelo del jugador (o de props/NPCs/armas). Tiene un sistema de combate opcional (`damage_zone`, `lock`, `force`, `hitscan`, `health_modifier`) basado en **consentimiento explícito** de cada cliente.

## Cadena de carga (`lua/autorun/pac_*_init.lua`)

Tres capas, cada una requiere la anterior y aborta con `error()` si falta:

```
pac_core_init.lua    → carga pac3/core/{client,shared}/ + pac3/libraries/      → define global `pac`
pac_editor_init.lua  → si no existe `pac`, incluye pac_core_init primero       → define global `pace` (UI del editor F1/menú)
pac_extra_init.lua   → si no existe `pace`, incluye pac_editor_init primero    → define global `pacx` (SWEPs, contraption, integraciones)
```
En servidor cada loader recorre el directorio correspondiente y hace `AddCSLuaFile` de todo recursivamente antes de `include` del `init.lua` de esa capa — **un archivo nuevo en `core/client/`, `editor/client/` o `extra/client/` no necesita registro manual**, se detecta automáticamente por `file.Find`.

`pac_restart.lua` (cliente) implementa `pac_restart`/`pac_ReloadParts`: borra todo rastro de `pac`/`pace`/`pacx` de globals/hooks/entidades y vuelve a cargar — usado para hotswap durante desarrollo. Si se está depurando algo y los cambios "no aparecen", probar `pac_restart` antes de asumir un bug.

`pac_version.lua` expone `pac_version`/`PAC_VERSION()`: si el addon vive en `addons/<algo>/.git`, reporta el commit; si no, asume que vino de Steam Workshop.

## Namespaces globales

| Global | Capa | Qué contiene |
|---|---|---|
| `pac` | core | Motor de partes (`pac.CreatePart`, `pac.registered_parts`, hooks, networking, mutators de entidad) |
| `pace` | editor | Todo lo de UI: árbol de partes, asset browser, settings, bans, wear/outfit |
| `pacx` | extra | SWEP de manos, contraption (props con pac), integraciones (pac2 compat, wire) |

## `core/` — motor de partes (sin UI)

```
core/client/
  class.lua, base_part.lua, base_drawable.lua, base_movable.lua   # Jerarquía base de toda parte (1482 líneas base_part.lua)
  parts.lua          # Registro: pac.CreatePart(name, owner, tbl, ...), pac.registered_parts
  parts/             # Un archivo por TIPO de parte: model.lua, bone.lua, light.lua, sound.lua,
                       #   damage_zone.lua, lock.lua, force.lua, hitscan.lua, health_modifier.lua (combate),
                       #   camera.lua, particles.lua, text.lua, trail.lua, proxy.lua, event.lua, command.lua, etc.
  parts/model/        # entity.lua, weapon.lua — variantes de "model" para entidades/armas
  parts/legacy/       # Versiones viejas de partes mantenidas por compatibilidad con outfits antiguos — no usar como referencia para partes nuevas
  hooks.lua          # Engancha eventos del motor (RenderScene, PlayerButtonDown, etc.) al sistema de partes
  part_pool.lua, max_render_time.lua  # Performance: object pooling y límite de tiempo de render
core/server/
  init.lua            # ConVars globales (pac_allow_mdl, pac_sv_nearest_life*) + orden de carga de effects/event/net_messages/in_skybox
  net_messages.lua    # Netstrings core: botones replicados, chat typing mirror, bullets en singleplayer
  in_skybox.lua        # Detección de skybox 3D (afecta visibilidad de partes)
core/shared/
  entity_mutators/    # blood_color.lua, draw_shadow.lua, model.lua, size.lua — cambios persistentes a la entidad dueña
  movement.lua, footsteps_fix.lua, http.lua, hash.lua
```
Para añadir un **tipo de parte nuevo**: copiar el archivo de `parts/` más parecido (estructura común: `PART.Name`, registro de variables con `self:GetSet(...)`/`StartStorableVars`/`EndStorableVars` de `class.lua`, hooks `Initialize`/`OnDraw`/`OnRemove`). No tocar `base_part.lua` salvo que el cambio deba aplicar a TODAS las partes.

## `editor/` — UI y administración

```
editor/client/
  panels/            # Paneles VGUI: editor.lua (ventana principal), pac_tree.lua, browser.lua (asset browser), properties.lua, lua_editor.lua
  parts.lua          # Metadata de UI por tipo de parte (íconos, categorías, tutoriales F1)
  settings.lua       # Menú de configuración — incluye las tablas de convars de combate (convar_params_combat_generic, convar_params_lock, ...)
  wear.lua, wear_filter.lua, show_outfit_on_use.lua, spawnmenu.lua, shortcuts.lua, translations/
editor/server/
  bans.lua            # Ban list general → garrysmod/data/pac_bans.txt (KeyValues)
  combat_bans.lua      # Ban/whitelist específico de combate → garrysmod/data/pac_combat_bans.txt
  pac_settings_manager.lua  # Sincroniza convars `pac_sv_*` servidor→cliente para mostrarlas en el menú de settings
  wear.lua, wear_filter.lua # Cola de "outfits" entrantes (pace.StreamQueue, máx 32 por jugador) — throttle de red
```
**Para un admin de este servidor**, lo más relevante para tunear sin tocar código son las convars `pac_sv_*` (límites de combate, prop protection, whitelisting) listadas en `editor/client/settings.lua` y `editor/server/pac_settings_manager.lua` — ambas tablas deben mantenerse en sync si se agrega una convar nueva (una la declara, la otra la sincroniza al cliente).

## Sistema de combate (consentimiento)

Partes `damage_zone`, `lock`, `force`, `hitscan`, `health_modifier` requieren que el objetivo haya dado consentimiento explícito vía convars de cliente (`pac_client_damage_zone_consent`, `pac_client_hitscan_consent`, `pac_client_force_consent`, `pac_client_grab_consent`, `pac_client_lock_camera_consent`), todas en `0` por defecto fuera de singleplayer/sandbox (ver `extra/shared/net_combat.lua`, `master_default`). El servidor además puede:
- Poner whitelist/blacklist de quién puede usar combate (`pac_sv_combat_whitelisting` + `editor/server/combat_bans.lua`).
- Limitar entidades afectadas por operación (`pac_sv_entity_limit_per_combat_operation`, `..._per_player_per_combat_operation`).
- Frenar mensajes de red abusivos (`pac_sv_combat_enforce_netrate*`).
- Bloquear todo en el próximo restart (`pac_sv_block_combat_features_on_next_restart`).

Si se reporta abuso/lag por PAC3 en este servidor, **mirar primero estas convars** antes de tocar código — están diseñadas exactamente para ese caso.

## `extra/` — integraciones opcionales

- `extra/shared/pac_weapon.lua`: SWEP de ejemplo (actualmente con `do return end` al inicio — deshabilitado).
- `extra/shared/hands.lua`: SWEP de "manos" usado para animaciones de agarre.
- `extra/client/contraption.lua` / `extra/server/contraption.lua`: soporte para que props con PAC se comporten como contraption (sprops/wire).
- `extra/client/pac2_compat.lua`: compatibilidad con outfits del viejo PAC2.
- `extra/client/wire_expression_extension.lua` + `lua/entities/gmod_wire_expression2/core/custom/pac.lua`: funciones de Wire Expression2 para controlar PAC desde circuitos — solo relevante si el addon Wiremod está instalado.

## `lua/libraries/`

Utilidades de soporte reusadas por core/editor: `animations.lua`, `expression.lua` (parser de expresiones para proxies/eventos), `resource.lua`, `urltex.lua`/`urlobj/` (descarga de texturas/modelos por URL), `webaudio.lua`/`webaudio/`. Si se necesita parsear una expresión de proxy o descargar un recurso externo, ya hay helpers aquí — no reimplementar.

## Integración con PointShop2

[[../pointshop2/CLAUDE.md|PointShop2]] restringe quién puede usar PAC3 en este servidor: `ps2/shared/sh_pacprotect.lua` engancha `PrePACConfigApply` y `PrePACEditorOpen` para exigir el permiso `pointshop2 usepac` si el setting `BasicSettings.LimitPACAccess` está activo. Si un jugador no puede aplicar su outfit o abrir el editor de PAC y parece un bug de PAC3, **revisar primero ese setting de PointShop2** antes de tocar código de este addon.

## Convención al modificar este addon

Como es upstream sin parches locales todavía: si se necesita un fix específico de este servidor, preferir un archivo nuevo en `lua/autorun/` (mismo patrón que se usó en `guatonesmod-actmod`) que parchee con `hook.Add`/override de función, en vez de editar los archivos de PAC3 directamente — así un update futuro desde GitHub no pierde el fix silenciosamente. Documentar cualquier parche de ese tipo en este archivo cuando se cree.
