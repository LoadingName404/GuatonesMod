"""
Formatters portados de relay.js: convierten los eventos que manda GMod
(bans, conexiones, status, fin de ronda, etc) en payloads listos para Discord.

Cada fmt_* devuelve una lista de {"delay": segundos, "payload": {...}} porque
algunos eventos (ej. round_end) pueden generar varios mensajes encadenados.
"""
import re
from datetime import datetime

from .discord_relay import chunk_lines


def steamid_to64(steamid):
    m = steamid and re.match(r"^STEAM_\d:(\d):(\d+)$", steamid)
    if not m:
        return "?"
    return str(76561197960265728 + int(m.group(2)) * 2 + int(m.group(1)))


def minutes_to_string(mins):
    mins = round(float(mins or 0))
    if mins <= 0:
        return "Permanente"
    if mins >= 1440:
        d = mins // 1440
        return f"{d} {'día' if d == 1 else 'días'}"
    if mins >= 60:
        h = mins // 60
        return f"{h} {'hora' if h == 1 else 'horas'}"
    return f"{mins} min"


def fmt_date(unix_ts):
    if not unix_ts or unix_ts <= 0:
        return "Nunca"
    d = datetime.fromtimestamp(unix_ts)
    return d.strftime("%d/%m/%Y %H:%M")


def local_ts():
    return f"[{datetime.now().strftime('%d/%m/%Y - %H:%M:%S')}]"


def iso_now():
    return datetime.utcnow().strftime("%Y-%m-%dT%H:%M:%S.") + f"{datetime.utcnow().microsecond // 1000:03d}Z"


ROLE_EMOJI = {0: "🟢", 1: "🔴", 2: "🔵"}


def role_label(role, role_str):
    return f"{ROLE_EMOJI.get(role, '⚪')} {role_str}"


def fmt_round_time(secs):
    m = int(secs // 60)
    s = secs % 60
    return f"{m:02d}:{s:05.2f}"


GAMEMODE_LABELS = {
    "cinema_modded":            "Cinema` <:cinema~1:1479553680859467776>",
    "deathrun":                 "DeathRun` <:deathrun:1479384533525856387>",
    "driveandseek":             "Drive and Seek` <:drs:1477567544096456775>",
    "extremefootballthrowdown": "Extreme Football Throwdown` <:eft:1470870082514190369>",
    "hideandseek":              "Hide and Seek`",
    "melonbomber":              "Melon Bomber` <:mb:1474852077544148992>",
    "murder":                   "Murder` <:murder:1466221013867040841>",
    "prop_hunt":                "Prop Hunt` <:ph:1466497808348483867>",
    "sandbox":                  "Sandbox` <:sandbox:1466180012557205632>",
    "stopitslender":            "Stop it, Slender!` <:slender:1466180027350651032>",
    "terrortown":               "Trouble in Terrorist Town` <:ttt:1466497752333680854>",
    "thehidden":                "The Hidden` <:hdn:1466220005493444628>",
    "trashcompactor":           "Trash Compactor` <:trash:1457489674560995482>",
    "youtoucheditlast":         "You Touched It Last` <:ytil:1466497785854562478>",
    "zombiesurvival":           "Zombie Survival` <:zs:1466220744383008820>",
}


def fmt_admin_ban(d):
    steamid64 = steamid_to64(d.get("steamid"))
    length_min = ((d.get("unban_ts", 0) - d.get("start_ts", 0)) / 60) if d.get("unban_ts", 0) > 0 else 0
    return [{"delay": 0, "payload": {"embeds": [{
        "title": f"🔨 Ban de Admin — {d.get('name')}",
        "color": 0xE74C3C,
        "fields": [
            {"name": "Jugador", "value": f"`{d.get('name')}`", "inline": True},
            {"name": "SteamID", "value": f"`{d.get('steamid')}`", "inline": True},
            {"name": "Admin", "value": f"`{d.get('admin')}`", "inline": True},
            {"name": "Razón", "value": f"`{d.get('reason')}`", "inline": False},
            {"name": "Duración", "value": f"`{minutes_to_string(length_min)}`", "inline": True},
            {"name": "Expira", "value": f"`{fmt_date(d.get('unban_ts'))}`", "inline": True},
        ],
        "footer": {"text": f"SteamID64: {steamid64}"},
        "timestamp": iso_now(),
    }]}}]


def fmt_admin_unban(d):
    steamid64 = steamid_to64(d.get("steamid"))
    return [{"delay": 0, "payload": {"embeds": [{
        "title": f"✅ Unban — {d.get('steamid')}",
        "color": 0x2ECC71,
        "fields": [
            {"name": "SteamID", "value": f"`{d.get('steamid')}`", "inline": True},
            {"name": "Por", "value": f"`{d.get('admin_name')}`", "inline": True},
        ],
        "footer": {"text": f"SteamID64: {steamid64}"},
        "timestamp": iso_now(),
    }]}}]


def fmt_connect_request(d):
    return [{"delay": 0, "payload": {
        "content": f"📡 **{d.get('name')}** solicitó conexión\n`{local_ts()}` | SteamID64: `{d.get('steamid64')}` | IP: `{d.get('ip')}`",
    }}]


def fmt_player_join(d):
    return [{"delay": 0, "payload": {
        "content": f"✅ **{d.get('nick')}** entró al servidor\n`{local_ts()}` | `{d.get('steamid')}` | `{d.get('ip')}`",
    }}]


def fmt_player_disconnect(d):
    return [{"delay": 0, "payload": {
        "content": f"❌ **{d.get('nick')}** se desconectó\n`{local_ts()}` | `{d.get('steamid')}`",
    }}]


def fmt_status_update(d):
    if d.get("offline"):
        return [{"delay": 0, "payload": {"content": "🔴 **Servidor GMod OFFLINE**"}}]
    gm_label = GAMEMODE_LABELS.get(d.get("gamemode"), f"{d.get('gamemode')}`")
    content = (
        "🟢 **Servidor GMod ONLINE**\n"
        f"Mapa: `{d.get('map')}`\n"
        f"Modo: `{gm_label}\n"
        f"Jugadores: **{d.get('players')}/{d.get('maxplayers')}**"
    )
    return [{"delay": 0, "payload": {"content": content}}]


def fmt_round_end(d):
    result_map = {
        0: "⬛ Sin resultado",
        1: "🟢 Ganan los Inocentes",
        2: "🔴 Ganan los Traidores",
        3: "🟡 Gana el Jester",
    }
    result = d.get("result")
    result_label = result_map.get(result, f"Resultado: {result}")
    lines = [f"**Ronda #{d.get('round_num')} terminada — {result_label}**"]

    for e in d.get("events", []):
        t = f"`{fmt_round_time(e.get('t', 0))}`"
        evt = e.get("evt")
        if evt == "dmg":
            lines.append(f"{t} DMG: **{e.get('an')}** [{role_label(e.get('ar'), e.get('ars'))}] → "
                         f"**{e.get('vn')}** [{role_label(e.get('vr'), e.get('vrs'))}] por **{e.get('dmg')}** dmg")
        elif evt == "kill":
            lines.append(f"{t} ☠️ KILL: **{e.get('an')}** [{role_label(e.get('ar'), e.get('ars'))}] eliminó a "
                         f"**{e.get('vn')}** [{role_label(e.get('vr'), e.get('vrs'))}] con `{e.get('wep')}`")
        elif evt == "kill_world":
            lines.append(f"{t} ☠️ KILL: **{e.get('vn')}** [{role_label(e.get('vr'), e.get('vrs'))}] murió (mundo/trampa)")

    result_list = []
    for i, chunk in enumerate(chunk_lines(lines)):
        text = ("*(continuacion)*\n" if i > 0 else "") + chunk
        result_list.append({"delay": i * 0.5, "payload": {"content": text}})
    return result_list


FORMATTERS = {
    "admin_ban": fmt_admin_ban,
    "admin_unban": fmt_admin_unban,
    "connect_request": fmt_connect_request,
    "player_join": fmt_player_join,
    "player_disconnect": fmt_player_disconnect,
    "status_update": fmt_status_update,
    "round_end": fmt_round_end,
}
