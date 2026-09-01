"""
Dynamic DNS contra Cloudflare: cada CF_CHECK_INTERVAL_S segundos revisa la IP
publica del servidor y, si cambio respecto a la ultima vez, actualiza el
registro A correspondiente en Cloudflare.

Guarda la ultima IP conocida en disco (state_ddns.json) para no pegarle a la
API de Cloudflare en cada chequeo si la IP no cambio, ni siquiera despues de
reiniciar el servicio.
"""
import json
import os
import threading
import time

import requests

from . import config

CF_API_BASE = "https://api.cloudflare.com/client/v4"
_STATE_PATH = os.path.join(config.BASE_DIR, "state_ddns.json")

# Un par de servicios publicos de "cual es mi IP", por si uno esta caido.
_IP_ECHO_SERVICES = [
    "https://api.ipify.org?format=json",
    "https://checkip.amazonaws.com",
]

_record_id_cache = {"id": None}


def _load_last_known_ip():
    if os.path.exists(_STATE_PATH):
        try:
            with open(_STATE_PATH) as f:
                return json.load(f).get("ip")
        except Exception:
            return None
    return None


def _save_last_known_ip(ip):
    with open(_STATE_PATH, "w") as f:
        json.dump({"ip": ip}, f)


def get_public_ip():
    """Consulta servicios publicos de echo de IP y devuelve la IPv4 publica actual, o None."""
    for url in _IP_ECHO_SERVICES:
        try:
            r = requests.get(url, timeout=10)
            r.raise_for_status()
            ip = r.json()["ip"] if "ipify" in url else r.text.strip()
            if ip:
                return ip
        except Exception as e:
            print(f"[DDNS] Error consultando {url}: {e}")
    return None


def _cf_headers():
    return {
        "Authorization": f"Bearer {config.CF_API_TOKEN}",
        "Content-Type": "application/json",
    }


def _get_record_id():
    """Busca el id del registro A por nombre en Cloudflare (y lo cachea en memoria)."""
    if _record_id_cache["id"]:
        return _record_id_cache["id"]

    url = f"{CF_API_BASE}/zones/{config.CF_ZONE_ID}/dns_records"
    params = {"type": "A", "name": config.CF_RECORD_NAME}
    r = requests.get(url, headers=_cf_headers(), params=params, timeout=10)
    r.raise_for_status()
    body = r.json()
    if not body.get("success"):
        raise RuntimeError(f"Cloudflare rechazo la busqueda del registro: {body.get('errors')}")

    results = body.get("result") or []
    if not results:
        raise RuntimeError(
            f"No existe un registro tipo A llamado {config.CF_RECORD_NAME!r} en esa zona. "
            f"Creal primero desde el dashboard de Cloudflare (ver guia)."
        )
    _record_id_cache["id"] = results[0]["id"]
    return _record_id_cache["id"]


def _update_dns_record(record_id, ip):
    url = f"{CF_API_BASE}/zones/{config.CF_ZONE_ID}/dns_records/{record_id}"
    payload = {
        "type": "A",
        "name": config.CF_RECORD_NAME,
        "content": ip,
        "ttl": config.CF_RECORD_TTL,
        "proxied": config.CF_RECORD_PROXIED,
    }
    r = requests.put(url, headers=_cf_headers(), json=payload, timeout=10)
    r.raise_for_status()
    body = r.json()
    if not body.get("success"):
        raise RuntimeError(f"Cloudflare rechazo la actualizacion: {body.get('errors')}")


def check_and_update():
    """Revisa la IP publica actual y actualiza Cloudflare solo si cambio."""
    if not config.CF_DDNS_ENABLED:
        return

    ip = get_public_ip()
    if not ip:
        print("[DDNS] No se pudo determinar la IP publica, se reintenta en el proximo ciclo")
        return

    if ip == _load_last_known_ip():
        return  # sin cambios, no hace falta llamar a Cloudflare

    try:
        record_id = _get_record_id()
        _update_dns_record(record_id, ip)
        _save_last_known_ip(ip)
        print(f"[DDNS] {config.CF_RECORD_NAME} actualizado -> {ip}")
    except Exception as e:
        print(f"[DDNS] Error actualizando Cloudflare: {e}")


def _loop():
    while True:
        check_and_update()
        time.sleep(config.CF_CHECK_INTERVAL_S)


def start_ddns_loop():
    if not config.CF_DDNS_ENABLED:
        print("[DDNS] Deshabilitado (CF_DDNS_ENABLED=false en el .env)")
        return
    threading.Thread(target=_loop, daemon=True).start()
    print(f"[DDNS] Habilitado: revisando IP publica cada {config.CF_CHECK_INTERVAL_S}s "
          f"para actualizar {config.CF_RECORD_NAME}")
