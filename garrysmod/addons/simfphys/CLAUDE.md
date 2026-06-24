# simfphys — guía para Claude

**"simfphys LUA Vehicles - Base"**, descargado de Steam Workshop ([id 771487490](https://steamcommunity.com/sharedfiles/filedetails/?id=771487490)). Autor: actualmente "Luna" en Steam ([perfil](https://steamcommunity.com/profiles/76561197995010235), cambia de nombre seguido), en GitHub publica como **SpaxscE**. Es contenido de terceros sin historial propio en este repo (solo el commit `2a4c91f3 [ADD] Simfphys`) — tratarlo como vendored, no como código propio del servidor.

Es la **base física** de vehículos simulados (entidad `gmod_sent_vehicle_fphysics_base` con física de ruedas real, no rieles tipo `prop_vehicle_*`). Por sí sola trae pocos vehículos de ejemplo; la mayoría de los autos que se ven en este servidor están definidos en **otro addon**.

## ⚠️ Este addon tampoco se autocarga, y los vehículos están repartidos en 2 addons

Igual que [[../d3bot/CLAUDE.md|D3bot]]: este addon **no tiene `lua/autorun/`**. Nada de `lua/simfphys/` se incluye solo — todo pasa por `garrysmod/addons/scripts/lua/autorun/gm_initializer.lua` (otro addon, el mismo "tráfico central" para todos los scripts por gamemode). Ahí, la tabla `GM_SCRIPTS` solo incluye `default/simfphys/simfphys_init.lua` (que a su vez hace `include("simfphys/init.lua")`, el bootstrap real de este addon) para los gamemodes **`hlrally`** y **`sandbox`**. **En cualquier otro gamemode, ni siquiera los 4 vehículos base de este addon se registran** — la entidad `gmod_sent_vehicle_fphysics_base` existe igual (GMod autocarga las carpetas de `lua/entities/`), pero `simfphys_vehicles` queda vacío y no hay nada que spawnear.

Además, los vehículos reales están repartidos en 2 addons:
- **Este addon (`simfphys/`)** solo define: `sim_fphys_jeep`, `sim_fphys_combineapc`, `sim_fphys_jalopy`, `sim_fphys_couch` (en `lua/simfphys/base_vehicles.lua`) — los vehículos de ejemplo que trae el addon de Workshop tal cual.
- **`addons/scripts/lua/guatonesmod/gamemode_scripts/default/simfphys/`** (otro addon de este repo) define el resto: `simfphys_extra.lua` (v8elite, van, charger, interceptor, alfons, dukes — modelos GTA V/policía) y `simfphys_prewar.lua` (pwhatchback, pwvan, pwmoskvich, pwtrabant, pwtrabant02, pwvolga, pwzaz, pwgaz52, pwliaz, pwavia — el pack "Half Life 2 - Prewar" de autos soviéticos). Esos dos archivos también solo se incluyen para `hlrally` y `sandbox` (mismas entradas de `GM_SCRIPTS`).
- Los **modelos/sonidos/materiales** de esos autos extra (carpetas `models/blu/`, `models/salza/`, `sound/simulated_vehicles/`, etc. — gaz52, moskvich, trabant, volga, zaz, hatchback, van, gtav) **viven en este addon (`simfphys/`)** aunque su registro Lua (`list.Set("simfphys_vehicles", ...)`) esté en el otro. Si un auto no aparece o tira error de modelo faltante, revisar primero si el gamemode activo es `hlrally`/`sandbox` y luego ambos addons — lo más probable es que el problema esté en `gm_initializer.lua` o en el Lua del otro addon, no en los assets de este.

## Estructura interna

```
lua/simfphys/
  base_functions.lua, base_lights.lua, base_vehicles.lua   # Funciones core + tabla de luces + los 4 vehículos base
  init.lua, anim.lua, view.lua
  client/   # hud.lua, damage.lua, lighting.lua, poseparameter.lua, seatcontrols.lua, tab.lua (menú de selección), fonts.lua
  server/   # damage.lua, exitpoints.lua, joystick.lua, poseparameter.lua, seatcontrols.lua, spawner.lua

lua/entities/gmod_sent_vehicle_fphysics_base/   # La entidad SENT real
  shared.lua, init.lua, cl_init.lua, spawn.lua, simfunc.lua, damage.lua, numpads.lua

lua/weapons/    # weapon_simfillerpistol (rellenar combustible), weapon_simremote (control remoto), weapon_simrepair
lua/effects/    # Partículas: backfire, engine_fire/smoke, exhaust, explosion, tiresmoke

gamemodes/sandbox/entities/weapons/gmod_tool/stools/simfphys*.lua
  # STools del menú Q (categoría simfphys): editor general, editor de marchas (gear), suspensión, ruedas,
  # sonidos, sonidos misceláneos, y un duplicador propio (necesario porque el duplicador genérico de
  # sandbox no replica bien todos los campos custom de estas entidades).
```

## Cómo se define un vehículo (`list.Set`)

Cada auto es una tabla `V` registrada con `list.Set("simfphys_vehicles", "id_unico", V)` — ver `base_vehicles.lua` como plantilla. Campos típicos: `Name`, `Model`, `Class` (siempre `"gmod_sent_vehicle_fphysics_base"`), `Category` (agrupa en el menú de spawn), y `Members = {...}` con toda la física: `Mass`, `LightsTable` (referencia a una tabla registrada por separado con `list.Set("simfphys_lights", "id", {...})`, ver `simfphys_prewar.lua`/`simfphys_extra.lua`), constantes de suspensión (`FrontConstant`/`RearConstant`/`...Damping`), radios de rueda, `SpeedoMax`, hooks opcionales (`OnTick`, `OnSpawn`, `OnDelete`, `OnDestroyed`).

**Para agregar un vehículo nuevo**: no tocar este addon — replicar el patrón en el archivo correspondiente de `addons/scripts/.../simfphys/` (o crear uno nuevo ahí), copiando la estructura de un `V` existente parecido. Las posiciones de luces (`Headlight_sprites`, `Turnsignal_sprites`, etc., en coordenadas locales al modelo) hay que medirlas a mano para cada modelo nuevo — no hay generador automático.

**Para habilitar simfphys en un gamemode nuevo**: agregar una entrada a `GM_SCRIPTS` en `gm_initializer.lua` (el otro addon) con `shared = {"default/simfphys/simfphys_init.lua", ...}` — sin eso, el gamemode nunca ve ningún vehículo de este addon aunque esté instalado.

## Convención al modificar

Es contenido de Workshop: si hace falta un fix, preferir un override/parche en `addons/scripts/...` (mismo criterio que con PAC3/ActMod) antes que editar archivos de `simfphys/` directamente, para poder reemplazar este addon por una versión más nueva de Workshop sin perder el fix.
