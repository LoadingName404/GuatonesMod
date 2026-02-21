# GMod TTT Server

## Gamemodes
- [DeathRun](https://github.com/Arizard/deathrun)
- [Extreme Football Throwdown](https://github.com/JetBoom/extremefootballthrowdown)
- [Hide And Seek](https://steamcommunity.com/sharedfiles/filedetails/?id=266512527)
- [Melon Bomber](https://steamcommunity.com/sharedfiles/filedetails/?l=spanish&id=237537750)
- [Murder](https://github.com/MechanicalMind/murder)
- [Prop Hunt](https://github.com/MrLuckyGamer/prophuntenhanced)
- [Sandbox](https://github.com/Facepunch/garrysmod/tree/master/garrysmod/gamemodes/sandbox) - Solo para desarrollo/debug
- [Stop it, Slender!](https://steamcommunity.com/sharedfiles/filedetails/?id=171728689)
- [Trouble in Terrorist Town](https://github.com/Facepunch/garrysmod/tree/master/garrysmod/gamemodes/terrortown)
- [The Hidden](https://github.com/Fortune117/thehidden) - [Content](https://github.com/Fortune117/hiddencontent)
- [Trash Compactor](https://steamcommunity.com/sharedfiles/filedetails/?id=495998201)
- [You Touched it Last](https://steamcommunity.com/sharedfiles/filedetails/?id=447829341)
- [Zombie Survival](https://github.com/jetboom/zombiesurvival)

## Addons de terceros
- [5x30](https://steamcommunity.com/sharedfiles/filedetails/?id=3661114195)
- [ActMod](https://steamcommunity.com/workshop/filedetails/?id=2538387266)
- [Base Anim-AM4](https://steamcommunity.com/workshop/filedetails/?id=2615656036)
- [ARTIST EMOTE PACK! +50](https://steamcommunity.com/sharedfiles/filedetails/?id=3621324076)
- [Enhanced Proximity Voice Chat](https://steamcommunity.com/sharedfiles/filedetails/?id=3293939372) (Ligeramente modificado)
- [Libk](https://github.com/ValentinFunk/LibK)
- [More Emotes](https://steamcommunity.com/workshop/filedetails/?id=3567487307)
- [Pac3](https://github.com/CapsAdmin/pac3)
- [Pointshop2](https://github.com/ValentinFunk/Pointshop2)
- [Pointshop2 Achievements](https://github.com/Phoenixf129-2/pointshop2-achievements/)
- [Pointshop2 Texthats](https://github.com/Kamshak/ps2-texthat)
- [ULib](https://github.com/TeamUlysses/ulib)
- [Ultimate Animation Pack](https://steamcommunity.com/sharedfiles/filedetails/?id=3576055105)
- [ULX](https://github.com/TeamUlysses/ulx)
- [Custom ULX Commands](https://steamcommunity.com/sharedfiles/filedetails/?id=718665054)

## Features (creaciones propias)
- Fix para cuerpos de TTT cuando usan el ActMod
- Fix para ActMod para poder usar emotes externos
- AFK Kicker
- AFK Killer para TTT
- Webhook send para discord
- Comandos personalizados para cada gamemode diferente
- Auto sapo mode
- Descaga automatica de recursos de workshop
- Auto-ban para personas con nombres y/o palabras dichas por chat prohidas
- Pantallas de cargas personalizadas dependiendo de mapa y de gamemode
- Penalizacion progresiva por karma para TTT
- Auto-Kicker de jugadores con VPN, necesario configurarlo para montaje
- Nombres chistoso para Murder

## Requisitos
- Ubuntu Server 20.04
- SteamCMD
- Steam account token

## Instalación
[Lista de addons](https://steamcommunity.com/sharedfiles/filedetails/?id=3421873490)

```bash
./srcds_run_x64 -game garrysmod -allowlocalhttp +maxplayers 24 +map gm_construct +gamemode sandbox +host_workshop_collection 3421873490 +sv_setsteamaccount CHANGEME
```
