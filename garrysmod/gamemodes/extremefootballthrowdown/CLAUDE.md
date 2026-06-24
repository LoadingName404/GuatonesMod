# Extreme Football Throwdown — guía para Claude

Gamemode de **William "JetBoom" Moodhe / noxiousnet.com** (mismo autor que [[../zombiesurvival/CLAUDE.md|Zombie Survival]] — se nota en los materiales `noxctf`/`noxiousnet` y en patrones de código compartidos como `nixthelag.lua`/`buffthefps.lua`, casi idénticos a los de `gamemode/perf/` de ZS). Dodgeball/fútbol americano exagerado: pelota, metas (`prop_goal`), trampas (cortadora de pasto `prop_mowertrap`), efectos de power-up (hielo, alcohol/`boozeball`, plumas). Cambios locales mínimos (2 commits: agregado + un rename de equipos).

## ⚠️ Requiere fretta13, no fretta

`extremefootballthrowdown.txt` declara `"base" "fretta13"` y `gamemode/shared.lua:1` hace `DeriveGamemode("fretta13")` — ver [[../fretta13/CLAUDE.md|fretta13]]. Es la única razón por la que esa carpeta sigue en el repo. No reapuntar a [[../fretta/CLAUDE.md|fretta]] (la versión moderna) sin probar a fondo; la API de Fretta cambió entre versiones.

## Sistema de estados (`gamemode/states/`)

Cada acción/animación de jugador (golpe, patada, placaje, forcejeo de poder, colocar trampa de cortadora, etc.) es un archivo en `states/` que se autoregistra en una tabla global `STATES` (patrón de auto-descubrimiento por `file.Find`, igual en espíritu al de `zombieclasses/` en ZS — mismo autor). Archivos: `punch1`, `kick1`, `divetackle`, `highjump`, `knockeddown`/`knockdownrecover`, `powerstruggle`/`powerstrugglewin`/`powerstrugglelose`, `mowertrapplace`, `arcanewandattack`, `beatingstickattack`, `bigpoleattack`, `trashbinattack`, `tomahawkride`, `spinnyknockdown`, `wave`, `preround`, `none`. **Para agregar una acción nueva, copiar el archivo de estado más parecido** en vez de meter lógica de animación dispersa en otro lado.

## Estructura

```
gamemode/
  sh_states.lua          # Registro de STATES (ver arriba)
  sh_roundtransitions.lua + round_transitions/slide.lua   # Transiciones entre fases de ronda
  sh_globals.lua / sh_animations.lua / sh_voice.lua / sh_translate.lua / languages/
  sh_obj_*_extend.lua / cl_obj_*_extend.lua / sv_obj_player_extend.lua   # Mismo patrón de extensión de
                          # metatables Entity/Player que usa ZS (obj_player_extend.lua, etc.)
  nixthelag.lua / buffthefps.lua   # Optimizaciones de rendimiento — copias del mismo sistema de ZS
  player_class/class_default.lua   # Clase de jugador (Fretta)
entities/entities/
  prop_ball, prop_goal, prop_balltrigger, prop_mowertrap, trigger_mowerblade, prop_waterballplatform
  status_jersey, status_featherballwings, status__base   # Buffs/efectos visuales (igual convención status_* que ZS)
  effect_boozeballimpact, effect_iceballimpact, projectile_arcanewand
```

## Convención al modificar

Por el parentesco directo con Zombie Survival (mismo autor, mismos patrones), si algo no es obvio acá, **el equivalente en `gamemode/zombiesurvival/` suele aclarar la convención** (p. ej. `obj_player_extend.lua`, el sistema de `status_*`, o el patrón de archivo-por-comportamiento). Cambios de balance (daño, velocidad, duración de power-ups) van directo en los archivos de `entities/`, no hay un `sh_options.lua` centralizado como en ZS — cada prop/status define sus propios valores.
