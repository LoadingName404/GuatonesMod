"""
Ruta /webhook: recibe eventos del servidor GMod (bans, conexiones, status, rondas,
chequeos de VPN) y los reenvia a Discord usando los formatters correspondientes.
Tambien expone /health.
"""
import threading

from flask import Blueprint, jsonify, request

from . import vpn
from .auth import check_token
from .discord_relay import schedule_or_send
from .formatters import FORMATTERS

bp = Blueprint("webhook", __name__)


@bp.route("/webhook", methods=["POST"])
def webhook():
    if not check_token():
        return "Forbidden", 403

    body = request.get_json(force=True, silent=True)
    if body is None:
        return "Bad JSON", 400

    channel = body.get("channel")
    vtype = body.get("type")
    data = body.get("data")
    payload = body.get("payload")
    persistent = body.get("persistent") is True

    if not channel:
        return "Missing channel", 400

    if channel == "vpn":
        if vtype == "vpn_check":
            vpn.handle_vpn_check((data or {}).get("ip"))
            return "OK", 200
        elif vtype == "vpn_query":
            return jsonify(vpn.handle_vpn_query((data or {}).get("ip")))
        else:
            return f"Unknown VPN type: {vtype}", 400

    if vtype is not None and data is not None:
        fmt = FORMATTERS.get(vtype)
        if not fmt:
            return f"Unknown type: {vtype}", 400
        for item in fmt(data):
            delay, p = item["delay"], item["payload"]
            if delay > 0:
                threading.Timer(delay, schedule_or_send, args=(channel, p, persistent)).start()
            else:
                schedule_or_send(channel, p, persistent)
    elif payload:
        schedule_or_send(channel, payload, persistent)
    else:
        return "Missing type+data or payload", 400

    return "OK", 200


@bp.route("/health", methods=["GET"])
def health():
    return jsonify({"ok": True})
