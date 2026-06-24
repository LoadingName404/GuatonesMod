# ULib — guía para Claude

Librería base de **Team Ulysses** ([ulyssesmod.net](https://ulyssesmod.net), Workshop id `557962238`) que sostiene a [[../ulx/CLAUDE.md|ULX]] y, por extensión, a cualquier addon de este servidor que use su sistema de permisos (`PermissionInterface` de [[../libk/CLAUDE.md|LibK]] consulta `ULib.ucl.query` si `ULib` existe). Vanilla de terceros: en este repo solo se le quitó metadata de repositorio (README/CHANGELOG/LICENSE/.build) — sin parches de lógica. No editar el core; si hace falta extenderlo, usar sus puntos de extensión (ver abajo).

## Carga

`lua/autorun/ulib_init.lua` → `ulib/init.lua` (server) o `ulib/cl_init.lua` (client). El servidor incluye en orden fijo: `defines` → `misc` → `util` → `hook` → `tables` → `shared/player` → `server/player` → `server/bans` → `messages` → `commands` → `server/concommand` → `server/util` → `sh_ucl` → `server/ucl` → `server/phys` → `server/player_ext` → `server/entity_ext` → `plugin` → `cami_global` → `cami_ulib`.

**Punto de extensión clave**: al final de `init.lua`, ULib escanea `file.Find("ulib/modules/*.lua")` (shared), `ulib/modules/server/*.lua` y `ulib/modules/client/*.lua`, e incluye todo lo que encuentre — **de cualquier addon instalado**, no solo el suyo. Así es como [[../ulx/CLAUDE.md|ULX]] se engancha: tiene un único archivo `lua/ulib/modules/ulx_init.lua` (dentro del addon de ULX, pero en la ruta de ULib) que dice `include("ulx/init.lua")`. Cualquier addon que quiera "arrancar después de que ULib esté listo" puede usar este mismo truco — un archivo en `lua/ulib/modules/` propio.

## UCL (Access Control List) — `shared/sh_ucl.lua` + `server/ucl.lua`

- `ucl.query(ply, access, hide)`: la función de chequeo de permisos. `access == nil` siempre da `true`. El host de un listen server tiene acceso total salvo que `hide = true`. **Esta es la función que `PermissionInterface.query` de LibK llama si detecta `ULib` global** — cualquier addon de este servidor que use esa interfaz pasa por acá.
- **Grupos** (`ucl.groups`): jerarquía con `inherit_from` (por defecto `user` → `operator` → `admin` → `superadmin`, redefinible). Persisten en **`data/ulib/groups.txt`** (KeyValues plano). `ucl.addGroup`, `ucl.groupAllow`, `ucl.renameGroup`, `ucl.setGroupInheritance`, `ucl.setGroupCanTarget`, `ucl.removeGroup`.
- **Usuarios** (`ucl.users`): a diferencia de los grupos, **se persisten en SQLite** (tabla `ulib_users`, vía `sql.Query`/`sql.TableExists` — la base de datos local de GMod, no MySQL), no en `users.txt` (esa ruta, `ULib.UCL_USERS`, sigue definida pero es solo para migración/legado). Columnas: `steamid, name, usergroup, allow (JSON), deny (JSON)`. `ucl.addUser`, `ucl.userAllow`, `ucl.removeUser`.
- **Backups**: `ucl.saveGroups()`/cambios de grupo válidos vuelven a escribir `groups.txt`; si el archivo está corrupto al cargar, se hace backup automático y se regenera con el default. Hay un sistema de backup/restore de usuarios hacia `data/ulib_backups/` (mantiene 30, ver `backups_to_keep`).
- `ucl.registerAccess(access, groups, comment, category)`: registra un string de permiso nuevo (p.ej. `"ulx kick"` o `"pointshop2 manageitems"`) para que aparezca en XGUI con grupos por defecto que lo heredan. **Cualquier addon que defina un comando con control de acceso debería registrar su access string acá** — si no, sigue funcionando pero no aparece listado en la UI de administración de grupos.
- Si algo de permisos no anda como se espera: revisar primero **`data/ulib/groups.txt`** (jerarquía) y la tabla SQLite `ulib_users` (no `users.txt`, que puede estar desactualizado u obsoleto).

## CAMI — `shared/cami_global.lua` + `shared/cami_ulib.lua`

CAMI ("Common Admin Mod Interface") es un estándar de interoperabilidad entre mods de administración (ULX, SAM, etc. — ver también [[../pointshop2/CLAUDE.md|PointShop2]], que registra permisos en los 3 a la vez). `cami_global.lua` es el shim genérico (no tocar, se regenera desde el repo oficial de CAMI vía el comentario `wget` en `cami_ulib.lua`); `cami_ulib.lua` es el puente específico de ULib: traduce queries de CAMI (`CAMI.PlayerHasAccess`, `CAMI.SteamIDHasAccess`) a `ucl.query` por debajo. Si otro admin mod (SAM, etc.) está instalado y usa CAMI, sus grupos/permisos pueden terminar sincronizados con los de ULib a través de este puente — los hooks `CAMI.OnUsergroupRegistered`/etc. en `cami_ulib.lua` son donde mirar si hay conflicto entre dos admin mods coexistiendo.

## Comandos — `shared/commands.lua` + `server/concommand.lua`

El framework `ULib.cmds` es lo que usa ULX (y cualquier módulo `lua/ulx/modules/sh/*.lua` o de otro addon, ver `mapvote`/`pointshop2`) para declarar comandos con autocompletado, validación de tipos y permisos:
- Tipos de argumento: `ULib.cmds.PlayerArg`, `StringArg`, `NumArg`, `BoolArg`, `ArgPlayer`, etc.
- Flags especiales (no son tipos, son banderas a pasar): `cmds.optional`, `cmds.takeRestOfLine` (junta el resto de la línea como un solo string, útil para razones de ban), `cmds.round` (redondea números), `cmds.restrictToCompletes`.
- `ULib.command(...)` (más bajo nivel que `ulx.command` de ULX) crea el objeto comando; `:addParam{...}`, `:defaultAccess(...)`, `:help(...)`.

## Bans — `server/bans.lua`

`ULib.BanMessage` es la plantilla con placeholders `{{REASON}}`, `{{TIME_LEFT}}`, `{{STEAMID}}`, `{{STEAMID64}}`, etc. — la real que ve el jugador puede estar sobreescrita en `data/ulx/banmessage.txt` (ULX la genera, ver su CLAUDE.md). `ULib.addBan`/`ULib.unban` disparan los hooks `ULib.HOOK_USER_BANNED`/`HOOK_USER_UNBANNED` — **estos son los hooks que escuchan los scripts de Discord de [[../scripts/CLAUDE.md|scripts]]** (`discord_bans.lua.example`).

## Hooks útiles definidos por ULib (`shared/defines.lua`)

Todos disparan en ambos realms salvo que se diga lo contrario. Los más relevantes para integraciones de otros addons: `ULib.HOOK_UCLAUTH` (jugador autenticado), `ULib.HOOK_UCLCHANGED` (cualquier cambio en grupos/usuarios), `ULib.HOOK_USER_BANNED`/`HOOK_USER_UNBANNED`, `ULib.HOOK_USER_KICKED`, `ULib.HOOK_GROUP_CREATED`/`REMOVED`/`RENAMED`, `ULib.HOOK_PLAYER_TARGET`/`HOOK_PLAYER_TARGETS` (permite a un addon interceptar y redirigir a quién apunta un comando antes de que se ejecute), `ULib.HOOK_COMMAND_CALLED`.

## Utilidades sueltas que vale la pena conocer antes de reimplementarlas

- `ULib.getUsers(targetString, ...)` / `ULib.getUser(...)`: parseo de "target strings" estilo ULX (`"*"`, `"!^"`, nombres parciales, grupos) — extensible vía `ULib.HOOK_GETUSERS_CUSTOM_KEYWORD`/`HOOK_GETUSER_CUSTOM_KEYWORD`.
- `ULib.fileWrite`/`fileRead`/`fileExists`/`backupFile`: helpers de archivo usados en todo ULib/ULX para `data/`.
- `ULib.queueFunctionCall`: corre algo el próximo frame (visto en `ulx/lib.lua` para el manejo de `noDie`).
- `server/phys.lua`, `server/player_ext.lua`, `server/entity_ext.lua`: extensiones de metatabla de `Player`/`Entity`/física usadas por comandos de ULX (freeze, ragdoll, etc.) — revisar antes de escribir una extensión equivalente.
