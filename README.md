# GMod Server — GuatonesMod

Servidor multi-gamemode de Garry's Mod. Cada gamemode y cada addon con personalizaciones tiene su propio `CLAUDE.md` (y, en varios casos, `README.es.md`) dentro de su carpeta — esos archivos son la fuente de verdad sobre qué está modificado localmente vs. qué es contenido de terceros sin tocar. Este README es solo el panorama general.

## Gamemodes

| Gamemode | Origen | Estado local |
|---|---|---|
| [Trouble in Terrorist Town](garrysmod/gamemodes/terrortown/CLAUDE.md) | Oficial (Bad King Urgrain) | El más modificado del server (55 commits propios) |
| [Zombie Survival](garrysmod/gamemodes/zombiesurvival/CLAUDE.md) | [JetBoom](https://github.com/jetboom/zombiesurvival) | Fork con balance fuertemente personalizado (50+ commits, juega sin sigils) |
| [Prop Hunt Enhanced](garrysmod/gamemodes/prop_hunt/CLAUDE.md) | [MrLuckyGamer](https://github.com/MrLuckyGamer/prophuntenhanced) | Cambios moderados (sonidos, taunts, voice chat) |
| [The Hidden](garrysmod/gamemodes/thehidden/CLAUDE.md) | [Fortune117](https://github.com/Fortune117/thehidden) | Ajustes puntuales (voice chat, arma de cámara) |
| [Murder](garrysmod/gamemodes/murder/CLAUDE.md) | [MechanicalMind](https://github.com/MechanicalMind/murder) | Cambios menores + integración con PointShop2 |
| [DeathRun](garrysmod/gamemodes/deathrun/CLAUDE.md) | [Arizard](https://github.com/Arizard/deathrun) | Cambios puntuales (integración con MapVote tiene un bug conocido) |
| [Extreme Football Throwdown](garrysmod/gamemodes/extremefootballthrowdown/CLAUDE.md) | [JetBoom](https://github.com/JetBoom/extremefootballthrowdown) | Casi vanilla, requiere la base `fretta13` (no la `fretta` nueva) |
| [MelonBomber](garrysmod/gamemodes/melonbomber/CLAUDE.md) | Workshop | Reemplazó a "Slashers"; sistema de victorias y límites de ronda reescritos |
| [Trash Compactor](garrysmod/gamemodes/trashcompactor/CLAUDE.md) | [Workshop 495998201](https://steamcommunity.com/sharedfiles/filedetails/?id=495998201) | Cambios mínimos |
| [You Touched it Last](garrysmod/gamemodes/youtoucheditlast/CLAUDE.md) | [Workshop 447829341](https://steamcommunity.com/sharedfiles/filedetails/?id=447829341) (Zet0r) | Vanilla |
| [Cinema](garrysmod/gamemodes/cinema_modded/CLAUDE.md) | Workshop | Vanilla, solo se agregó un mapa |
| [Drive and Seek](garrysmod/gamemodes/driveandseek/CLAUDE.md) | [Workshop 3253497094](https://steamcommunity.com/sharedfiles/filedetails/?id=3253497094) | Vanilla (revert a versión estable tras un intento de update) |
| [HL Rally](garrysmod/gamemodes/hlrally/CLAUDE.md) | ⚠️ Recreación propia asistida por IA, no es contenido de Workshop | En desarrollo activo (alpha), usa vehículos simfphys |
| [Sandbox](garrysmod/gamemodes/sandbox/CLAUDE.md) | Oficial Facepunch | Sin código propio — todo lo que se ve viene de addons (PAC3, ActMod, simfphys, ULXCustom, PointShop2) |
| `base`, `fretta`, `fretta13` | Oficiales/terceros | Bases para otros gamemodes, no pensadas para jugarse directo (`fretta13` se mantiene solo porque Extreme Football Throwdown lo requiere) |

## Addons propios / con personalización fuerte

| Addon | Qué hace |
|---|---|
| [scripts](garrysmod/addons/scripts/CLAUDE.md) | Carpeta de scripts sueltos del servidor: anti-AFK, anti-VPN, ban automático por palabras/links prohibidos, logs a Discord (vía el relay Python, ver [relay-gmod/](relay-gmod/)), pantallas de carga dinámicas, comandos de consola por gamemode/mapa, fixes puntuales de TTT/Murder/ActMod |
| [d3bot](garrysmod/addons/d3bot/CLAUDE.md) | IA de bots zombi/superviviente para Zombie Survival (fork de AzBot) |
| [ZS ULX Custom](garrysmod/addons/zs_ulx_custom/CLAUDE.md) | Comandos ULX para administrar partidas de Zombie Survival |
| [ULXCustom](garrysmod/addons/ulxcustom/CLAUDE.md) | Comandos extra para ULX (tercera persona, fun/utility) con cambios locales activos |
| [TTT ULX](garrysmod/addons/ttt%20ulx/CLAUDE.md) | Comandos ULX para TTT (de terceros, sin cambios locales) |
| [MapVote](garrysmod/addons/mapvote/CLAUDE.md) | Votación de mapas/gamemodes + Rock The Vote, integrado con ULX |
| [PointShop2 Achievements](garrysmod/addons/pointshop2-achievements/CLAUDE.md) | Logros hechos a medida para este servidor sobre PointShop2 |
| [guatonesmod-actmod](garrysmod/addons/guatonesmod-actmod/CLAUDE.md) + [-content](garrysmod/addons/guatonesmod-actmod-content/) | Emotes/animaciones (ActMod); core de terceros ofuscado, parches propios en archivos separados |

## Addons de terceros (sin cambios de lógica, o mínimos)

- [LibK](garrysmod/addons/libk/CLAUDE.md) — framework base (ORM, permisos, RPC) usado por PointShop2 y sus DLCs
- [PointShop2](garrysmod/addons/pointshop2/CLAUDE.md) + [Texthat](garrysmod/addons/pointshop2-texthat/CLAUDE.md) + [Gamble](garrysmod/addons/ps2-gamble-1.3.1/CLAUDE.md) — tienda de cosméticos por puntos
- [PAC3](garrysmod/addons/pac3/CLAUDE.md) — personalización de apariencia
- [ULib](garrysmod/addons/ulib/CLAUDE.md) / [ULX](garrysmod/addons/ulx/CLAUDE.md) — librería base y admin mod de Team Ulysses
- [simfphys](garrysmod/addons/simfphys/CLAUDE.md) — vehículos (solo se carga en `sandbox`/`hlrally`)
- `ttt_classic_weapons_remake`, `ttt_scp_weapons`, `ttt_weapons` — packs de armas de Workshop para TTT
- Enhanced Proximity Voice Chat (ligeramente modificado), 5x30, Base Anim-AM4, Artist Emote Pack, More Emotes, Ultimate Animation Pack — cosméticos/animaciones de Workshop sin cambios de lógica

## Features propias del servidor

- Anti-AFK genérico (kick) + anti-AFK de ronda para TTT/Murder/ZS (kill)
- Auto-ban por palabras/links de hacks/cheats en chat o nombre de conexión
- Auto-kick de VPN (vía relay + proxycheck.io) — desactivado hasta configurar token
- Logs de partidas/bans/conexiones a Discord (vía el relay Python — producción en `/opt/relay-gmod`, copia de dev/test en [relay-gmod/](relay-gmod/) —, desactivado hasta configurar token)
- Pantallas de carga dinámicas por mapa/gamemode
- Penalización progresiva por karma en TTT (desactivado, requiere configurar)
- Identidad aleatoria del asesino en Murder usando modelos de PointShop2
- "Modo Sapo": muertos/espectadores pueden hablarle global a los vivos cuando casi termina la ronda en TTT
- Fix de cuerpos de TTT al usar ActMod
- Comandos de administración propios para Zombie Survival vía ULX

> Nota: varios de estos scripts viven como `.lua.example` (plantillas sin credenciales reales) hasta que se configuran — ver [scripts/CLAUDE.md](garrysmod/addons/scripts/CLAUDE.md).

## Requisitos

- Ubuntu Server 20.04+
- SteamCMD
- Steam account token

## Instalación

[Lista de addons de Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3421873490)

```bash
./srcds_run_x64 -game garrysmod -allowlocalhttp +maxplayers 24 +map gm_construct +gamemode sandbox +host_workshop_collection 3421873490 +sv_setsteamaccount CHANGEME
```

## Para Claude / futuras sesiones

No releer todo el código de un addon o gamemode antes de modificarlo — primero leer su `CLAUDE.md` (y `README.es.md` si existe, para comportamiento de cara al jugador). Si un `CLAUDE.md` queda desactualizado tras un cambio real, actualizarlo en el mismo commit.
