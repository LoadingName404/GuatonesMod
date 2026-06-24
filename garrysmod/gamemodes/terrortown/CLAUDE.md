# Trouble in Terrorist Town — guía para Claude

Gamemode oficial **"Trouble in Terrorist Town" (TTT) por Bad King Urgrain** (badking.net) — 256 archivos. El gamemode con más historial de cambios locales de este servidor (55 commits). Cross-referencias: [[../../addons/ttt%20ulx/CLAUDE.md|TTT ULX]] (comandos de admin), [[../../addons/pointshop2/CLAUDE.md|PointShop2]] (`ps2/modules/ttt_integration/`), [[../../addons/guatonesmod-actmod/CLAUDE.md|ActMod]] (`terrortown/actmod_ttt_fix.lua` en [[../../addons/scripts/CLAUDE.md|scripts]] limpia el estado visual si ActMod lo deja raro al morir), [[../../addons/ulib/CLAUDE.md|ULib]]/[[../../addons/ulx/CLAUDE.md|ULX]] (varias mecánicas de este gamemode llaman `RunConsoleCommand("ulx", ...)` directamente, ver abajo).

Hay **3 addons adicionales de armas de Workshop** para este gamemode (`ttt_classic_weapons_remake`, `ttt_weapons`, `ttt_scp_weapons` — instalados vía `resource_workshop.lua` de `scripts`) que no se documentan aquí; este archivo cubre solo `gamemode/terrortown/` (el roster base de 32 armas + el motor del gamemode).

## Estructura

```
gamemode/
  init.lua / shared.lua / cl_init.lua   # Bootstrap + convars + roles (ROLE_INNOCENT/TRAITOR/DETECTIVE)
  karma.lua          # Sistema de karma — ver sección dedicada abajo, tiene una regla local nueva
  traitor_state.lua  # Estado de la ronda desde la perspectiva de quién es traidor/sabe qué
  scoring.lua / scoring_shd.lua / cl_scoring*.lua   # Puntaje/créditos al final de ronda
  weaponry_shd.lua / equip_items_shd.lua            # Registro de armas/equipo comprable — ver patrón de extensión abajo
  admin.lua           # Comandos admin nativos de TTT (distintos de los de TTT ULX)
  corpse.lua / corpse_shd.lua   # Sistema de cadáveres/identificación de cuerpos
  radar.lua / cl_radar.lua      # Radar del Detective
  propspec.lua        # "Prop espectador" (espectadores pueden poseer props)
  lang/<idioma>.lua + lang_shd.lua + cl_lang.lua   # Sistema de traducciones (14 idiomas)
entities/entities/ttt_c4/, ttt_traitor_button/      # Las únicas 2 entidades en carpeta propia; el resto de SENTs de TTT son archivos sueltos
entities/weapons/weapon_ttt_*.lua, weapon_zm_*.lua  # Roster base (ítems de traidor/detective con prefijo ttt_, armas de fuego genéricas con prefijo zm_, heredado de Zombie Master)
```

## Karma — incluye una regla local que no es de BadKing

`gamemode/karma.lua`: el karma empieza en `ttt_karma_starting` (1000), sube por ronda limpia (`ttt_karma_round_increment`) y por matar traidores (`ttt_karma_traitorkill_bonus`), baja por matar inocentes (`ttt_karma_kill_penalty`, proporcional al karma de la víctima). Si cae bajo `ttt_karma_low_amount`, autokick/autoban (`ttt_karma_low_autokick`/`ttt_karma_low_ban`, con `ttt_karma_low_ban_minutes`).

**Regla agregada localmente** (commit `8b406d1b`): cuando un inocente mata a otro inocente (RDM), a la víctima se le marca `victim.karma_teamkiller_until = CurTime() + ttt_karma_teamkiller_grace` (convar nueva, default 60s). Si alguien mata a esa víctima marcada **dentro de esa ventana**, el asesino **no recibe penalización de karma** — la idea es no castigar a quien "venga" un RDM reciente. Si se reporta que "el karma no bajó cuando debería" tras un RDM en cadena, revisar primero si la víctima tenía el flag activo, no asumir que es un bug del sistema base de BadKing.

> Nota: [[../../addons/scripts/CLAUDE.md|scripts]] tiene además `ttt_karma_progressive_ban.lua.example` (actualmente inactivo, `.example`) que reemplazaría el ban fijo de 60 min por uno progresivo (15m→30m→60m...) y detecta desconexión para evitar ban — ver ese addon. Si se activa, interactúa con `KARMA.cv.autoban`/`bantime` de este archivo.

## Patrón de extensión de BadKing — usarlo en vez de editar las tablas a mano

`equip_items_shd.lua` documenta su propio mecanismo de extensión (comentario del autor original, no agregado por este servidor): para añadir equipo nuevo a Traidor/Detective, **no editar `EquipmentItems` directamente** — hacer `table.insert(EquipmentItems[ROLE_X], {...})` desde un script propio (server+client), usando `GenerateNewEquipmentID()` para el `id` (evita colisión con otros addons que sigan la misma convención). El roster de armas en sí (`WEPS` en `weaponry_shd.lua`) se resuelve desde `util.WeaponForClass`, no desde una tabla centralizada — cada arma se autorregistra como SWEP normal de GMod con campos `Kind`/`WEAPON_EQUIP`.

## Cambios locales de comportamiento (no son balance numérico)

- **`init.lua`, anti-cambio-de-nombre** (commit `3934027f`): si un jugador cambia de nick en plena ronda, el castigo nativo de BadKing era kick/ban (`ttt_namechange_bantime`). Acá se reemplazó por `RunConsoleCommand("ulx", "slay", ply:Nick(), "100")` — mata al jugador en vez de expulsarlo, y resetea `ply.spawn_nick` para no re-castigarlo en bucle. **Requiere que ULX esté instalado** (llama al comando directamente, no a través de `ULib`).
- Varias armas (`weapon_zm_shotgun.lua`/Escopeta, `weapon_ttt_glock.lua`, Five-SeveN, USP-S, XM1014, H.U.G.E-249, Newton/Magnetopalo) tuvieron múltiples reworks de balance/ironsight/holdtype en commits separados — **antes de tocar una de estas armas, correr `git log -- entities/weapons/weapon_<nombre>.lua`** para ver el historial real, igual que en Zombie Survival.
- `weapon_ttt_smokegrenade.lua`/`weapon_zm_molotov.lua`: mecánica agregada localmente donde el humo de la granada de humo puede apagar fuego (commit `27585149`).
- Traducciones en `lang/spanish.lua` editadas/restauradas varias veces (commits `85bc1613`, `4700a5f8`, `df83f64e`) — no asumir que el español actual es el de BadKing original.

## Convención al modificar

- Para agregar equipo de Traidor/Detective: seguir el patrón `table.insert(EquipmentItems[...], ...)` con `GenerateNewEquipmentID()`, no editar la tabla base.
- Para un ajuste de balance de arma: el archivo es de este gamemode (no vendored de Workshop), se puede editar directo — seguir la convención de commits `[TTT]` ya usada.
- Si se toca `karma.lua`, recordar que la regla de gracia de 60s para RDM es intencional y local — no es parte de BadKing TTT, así que no aparece en ninguna documentación externa del gamemode.
