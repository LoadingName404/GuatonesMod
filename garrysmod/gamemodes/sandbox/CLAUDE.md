# sandbox — guía para Claude

El gamemode **`sandbox`** oficial de Garry's Mod (no es contenido de este servidor). Deriva de [[../base/CLAUDE.md|base]]. Los únicos commits que lo tocan (`af6cdec7`, `a9ac7983`) son sincronizaciones con actualizaciones del propio GMod — igual que `base`, no hay lógica propia de este servidor en esta carpeta.

## Por qué es el gamemode "más cargado" de addons sin tener código propio

Casi todo lo que un jugador asocia con "sandbox" en este servidor en realidad viene de addons externos, no de esta carpeta:
- [[../../addons/pac3/CLAUDE.md|PAC3]] y [[../../addons/guatonesmod-actmod/CLAUDE.md|ActMod]]: cosméticos/animaciones, funcionan en cualquier gamemode pero se usan sobre todo acá.
- [[../../addons/simfphys/CLAUDE.md|simfphys]]: vehículos — **solo se carga para `sandbox` y `hlrally`** (vía `gm_initializer.lua` de [[../../addons/scripts/CLAUDE.md|scripts]]).
- [[../../addons/ulxcustom/CLAUDE.md|ULXCustom]]: el sistema de tercera persona y demás comandos de fun/utility se usan mayormente en sandbox.
- [[../../addons/pointshop2/CLAUDE.md|PointShop2]] y sus extensiones: la tienda de cosméticos.
- `gamemode/spawnmenu/` y `entities/weapons/gmod_tool/` acá sí son código nativo (el menú Q y el framework de STools) — los STools de cada addon (`simfphysduplicator`, `simfphyseditor`, etc.) se agregan a esto desde sus propios addons, no se editan acá.

## Convención al modificar

No tocar esta carpeta para agregar features de gameplay — eso va en el addon correspondiente, registrándose en los puntos de extensión nativos de sandbox (`gmod_tool/stools/`, `spawnmenu/`, hooks de `PlayerSpawn`-equivalentes). Si GMod se actualiza, sincronizar igual que `base` (diff contra una instalación limpia, no contra el historial de este repo).
