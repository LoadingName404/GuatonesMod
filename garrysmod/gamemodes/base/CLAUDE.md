# base — guía para Claude

El gamemode **`base`** que viene incluido con Garry's Mod (no es contenido de este servidor). Todo gamemode de este repo lo usa como cimiento, directa o indirectamente (`"base" "base"` en su `.txt`, o por herencia transitiva vía Fretta — ver [[../fretta/CLAUDE.md|fretta]]).

## Qué hay acá

Lo esencial de un jugador/entidad/arma genérico de GMod: `player.lua` (metatable base de `Player`), `player_class/player_default.lua`, `weapons/weapon_base/`, `entities/base_entity` / `base_anim` / `base_ai` / `base_nextbot` / `base_brush` / `base_point` (clases base de SENT), gravity gun, scoreboard/HUD/deathnotice genéricos, `npc.lua`.

## Por qué casi nunca hay que tocar esto

Los pocos commits que tocan esta carpeta (`af6cdec7`, `a9ac7983`) son **sincronizaciones con actualizaciones del propio Garry's Mod** ("actualizaron el gmod loco", "se actualizó gmod a la última versión") — no son customizaciones de este servidor, son el archivo base oficial de Valve/Facepunch puesto al día. **No es el lugar para agregar lógica específica de un gamemode** — eso va en el gamemode que deriva de este (`base/base/base` en su `.txt`) o, si es realmente transversal a todos los gamemodes del servidor, en [[../../addons/scripts/CLAUDE.md|scripts]] (`gm_initializer.lua`, gateado por `engine.ActiveGamemode()`).

Si GMod se actualiza y hay que sincronizar esta carpeta con la nueva versión oficial, **diff contra los archivos stock de una instalación limpia de GMod**, no contra el historial de este repo — el objetivo es que quede igual a Valve, no "mejorado".
