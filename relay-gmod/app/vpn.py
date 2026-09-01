"""
Chequeo de VPN/proxy via proxycheck.io, con cache en memoria de 10 minutos.

Flujo tipico:
  1. GMod manda "vpn_check" con la IP -> handle_vpn_check dispara el chequeo en background.
  2. GMod pregunta "vpn_query" mas tarde -> handle_vpn_query devuelve el resultado (o "pending").
"""
import threading
import time

import requests

from . import config

vpn_cache = {}
vpn_cache_lock = threading.Lock()


def _cache_cleanup_loop():
    while True:
        time.sleep(5 * 60)
        cutoff = time.time() - 10 * 60
        with vpn_cache_lock:
            for ip in list(vpn_cache.keys()):
                if vpn_cache[ip]["ts"] < cutoff:
                    del vpn_cache[ip]


def start_cache_cleanup():
    threading.Thread(target=_cache_cleanup_loop, daemon=True).start()


def check_proxyio(ip, api_key):
    try:
        url = f"https://proxycheck.io/v2/{ip}?vpn=1&asn=1"
        if api_key:
            url += f"&key={api_key}"
        r = requests.get(url, headers={"User-Agent": "GMod-Relay/1.0"}, timeout=10)
        info = r.json().get(ip)
        return bool(info) and (info.get("vpn") == "yes" or info.get("type") == "VPN")
    except Exception:
        return False


def handle_vpn_check(ip):
    if not ip:
        return
    with vpn_cache_lock:
        already = ip in vpn_cache
        if not already:
            vpn_cache[ip] = {"pending": True, "ts": time.time()}
    if already:
        return

    def worker():
        is_vpn = check_proxyio(ip, config.VPN_API_KEY)
        with vpn_cache_lock:
            vpn_cache[ip] = {"vpn": is_vpn, "pending": False, "ts": time.time()}
        print(f"[VPN] {ip} -> {'VPN detectada' if is_vpn else 'OK'}")

    threading.Thread(target=worker, daemon=True).start()


def handle_vpn_query(ip):
    with vpn_cache_lock:
        cached = vpn_cache.get(ip)
        if not cached or cached.get("pending"):
            return {"status": "pending"}
        return {"status": "ok", "vpn": cached.get("vpn")}
