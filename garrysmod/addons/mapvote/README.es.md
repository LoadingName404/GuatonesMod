# MapVote

Addon de votación de mapas y gamemodes para Garry's Mod. Permite iniciar votaciones manuales o automáticas al terminar una ronda/tiempo de juego, incluye Rock The Vote (RTV) para que los jugadores adelanten el cambio de mapa, y un menú de administración (`mvmenu`) para configurar todo desde el juego.

## Comandos de consola

| Comando | Quién puede usarlo | Descripción |
|---|---|---|
| `mapvote [mapa]` | SuperAdmin (o Admin desde el menú/ULX) | Inicia una votación de mapa. Si se indica un mapa, se fuerza ese mapa. |
| `unmapvote` | SuperAdmin | Cancela la votación de mapa en curso. |
| `ungmvote` | SuperAdmin | Cancela la votación de gamemode en curso. |
| `mvmenu` | Admin | Abre el menú gráfico de configuración del addon (cliente). |
| `mapvote_getGamemodes` | Admin | Imprime en consola la lista de gamemodes instalados. |
| `mapvote_getMaps` | Admin | Imprime en consola la lista de mapas instalados. |
| `mapvote_getCurrentGamemode` | Admin | Imprime información del gamemode actual. |
| `mapvote_writeAddonListToFile` | Admin | Guarda la lista de addons instalados en `data/mapvote`. |
| `mapvote_writeGamemodeListToFile` | Admin | Guarda la lista de gamemodes instalados en `data/mapvote`. |
| `mapvote_genGamemodeNameList` | Admin | Guarda en `data/mapvote` la relación entre nombres internos y títulos de gamemodes. |

Si el servidor no tiene ULX instalado, también se pueden usar por chat (solo SuperAdmin): `!mapvote [mapa]`, `!gmvote [gamemode]`, `!unmapvote` / `!ungmvote`.

### Rock The Vote (RTV)

Cualquier jugador puede escribir `!rtv`, `/rtv` o `rtv` en el chat para votar por un cambio de mapa anticipado. También existe el comando de consola `rtv_start`.

## ConVars

| ConVar | Valor por defecto | Descripción |
|---|---|---|
| `mapvote_debug` | `0` | Activa el modo debug, que imprime en consola el contenido de las tablas internas del addon. |
| `mapvote_language` (cliente) | `english` | Idioma del menú de MapVote. |
| `mapvote_LayoutMenu` | `1` | Cambia el diseño/layout del menú de votación. |

### ConVars de límite de rondas por gamemode (auto-mapvote)

Estas convars definen, por gamemode, cuántas rondas (o segundos, en los gamemodes marcados con *tiempo*) deben pasar antes de iniciar automáticamente una votación de mapa. Se crean dinámicamente solo si el gamemode correspondiente está activo.

| Gamemode | ConVar | Valor por defecto |
|---|---|---|
| Last Stand 2 | `mapvote_lst_maxrounds` | `1` |
| ScreenHack | `mapvote_sc_maxrounds` | `3` |
| Among Us | `mapvote_au_maxrounds` | `3` |
| Guess Who | `mapvote_gw_maxrounds` | `6` |
| Hide and Seek | `mapvote_hns_maxrounds` | `6` |
| Bug Boys | `mapvote_bb_maxrounds` | `1` |
| BaseBuild | `mapvote_baseb_maxrounds` | `1` |
| Zombie Survival | `mapvote_zombiesurvival_maxrounds` | `3` |
| Melon Bomber | `mapvote_melonbomber_maxrounds` | `8` |
| Prop Hunt | `mapvote_prophunt_maxrounds` | `8` |
| G-Surf *(tiempo)* | `mapvote_g-surf_maxtime` | `1200` |
| Tileman *(tiempo)* | `mapvote_tileman_maxtime` | `1200` |
| Elevator *(tiempo)* | `mapvote_elevator_maxtime` | `1800` |
| Murder | `mapvote_murder_maxrounds` | `8` |
| Homicide Modded | `mapvote_homicide_modded_maxrounds` | `8` |
| Homicide | `mapvote_homicide_maxrounds` | `8` |
| Half-Life 2 Deathmatch | `mapvote_halflife_deathmatch_maxrounds` | `2` |
| The Hidden: Iris Edition | `mapvote_thehiddeniris_maxrounds` | `8` |
| Trouble in Terrorist Town | `mapvote_terrortown_maxrounds` | `6` |

## Configuración (`data/mapvote/config.txt`)

Además de las convars, el addon usa un archivo de configuración propio (editable desde `mvmenu`) que controla, entre otras cosas, los parámetros de RTV: porcentaje de jugadores necesario, tiempo de espera entre RTVs, tiempo de espera tras un cambio de mapa y la cantidad mínima de jugadores requerida para permitir RTV.

> **Nota:** `allowRTV` (y el resto de los valores de RTV) se leen de `config.txt` una sola vez, cuando el addon carga (inicio del servidor / carga del gamemode). Si editas el archivo a mano o guardas cambios desde `mvmenu` mientras el servidor está corriendo, el valor en memoria que usa `!rtv` no se actualiza — vas a seguir viendo "RTV has been disabled by the server" (u otro valor viejo) hasta que reinicies el servidor o se recargue el gamemode.
