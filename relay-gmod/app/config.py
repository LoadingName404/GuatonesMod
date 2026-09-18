"""
Configuracion centralizada del relay.

TODOS los valores configurables (tokens, rutas, webhooks, etc) viven en el
archivo .env de la raiz del proyecto. Este archivo solo los lee y los expone
como constantes de Python para el resto de la app.

Si falta una variable obligatoria en el .env, la app falla al arrancar con un
mensaje explicando cual falta, en vez de usar un valor por defecto en silencio.
"""
import os

from dotenv import load_dotenv

load_dotenv()  # carga el .env de la raiz del proyecto si existe

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def _env(name, default=None):
    return os.environ.get(name, default)


def _require(name):
    value = os.environ.get(name)
    if not value:
        raise RuntimeError(
            f"Falta la variable de entorno {name!r}. "
            f"Copia .env.example a .env y completa los valores (ver README)."
        )
    return value


def _env_bool(name, default=False):
    value = os.environ.get(name)
    if value is None:
        return default
    return value.strip().lower() in ("1", "true", "yes", "on")


# ==================== CONFIGURACION GENERAL ====================
LISTEN_HOST = _env("RELAY_HOST", "127.0.0.1")
LISTEN_PORT = int(_env("RELAY_PORT", "9001"))  # mismo puerto que usaba el relay.js -> Apache ya apunta aca

RELAY_TOKEN = _require("RELAY_TOKEN")

# ==================== CONFIGURACION TTS (Piper) ====================
PIPER_BIN = _require("PIPER_BIN")
FASTDL_TTS_DIR = _require("FASTDL_TTS_DIR")
MAX_TEXT_LEN = int(_env("MAX_TEXT_LEN", "200"))
FFMPEG_BIN = _env("FFMPEG_BIN", "ffmpeg")

# Los modelos de voz son datos estructurados (no un simple par clave/valor), asi
# que se quedan como diccionario de Python en vez de ir al .env. Si instalas un
# modelo nuevo, agregalo aca y crea el item correspondiente en Pointshop2.
# ITEM.static.VoiceId = "<key>" en lua/kinv/items/pointshop/sh_item_ttsvoice_*.lua
VOICES = {
    "es_es_sharvard": {
        "label": "Español (Sharvard)",
        "model": "/home/loading/projects/piper/models/es_ES-sharvard-medium.onnx",
    },
    "es_ar_daniela": {
        "label": "Español (Argentina, Daniela)",
        "model": "/home/loading/projects/piper/models/es_AR-daniela-high.onnx",
    },
    "jorge_loquendo":{
        "label": "Español (Loquendo, Jorge)",
        "model": "/home/loading/projects/piper/models/jorge_loquendo.onnx",
    },
    "juan_loquendo":{
        "label": "Español (Loquendo, Juan)",
        "model": "/home/loading/projects/piper/models/juan_loquendo.onnx",
    },
    "hatsume_miku": {
        "label": "Español (Hatsume Miku)",
        "model": "/home/loading/projects/piper/models/hatsume_miku.onnx",
    },
    "kasane_teto": {
        "label": "Español (Kasane Teto)",
        "model": "/home/loading/projects/piper/models/kasane_teto.onnx",
    },
}

# ==================== CONFIGURACION DISCORD RELAY ====================
WEBHOOKS = {
    "status":      _require("WEBHOOK_STATUS"),
    "ttt":         _require("WEBHOOK_TTT"),
    "connections": _require("WEBHOOK_CONNECTIONS"),
    "bans":        _require("WEBHOOK_BANS"),
}

VPN_API_KEY = _env("VPN_API_KEY", "")

STATE_FILES = {"status": os.path.join(BASE_DIR, "state_status.json")}

# ==================== BATCH / DEBOUNCE ====================
BATCH_CHANNELS = {"connections"}
BATCH_DELAY_S = int(_env("BATCH_DELAY_S", "5"))
DEBOUNCE_STATUS_S = int(_env("DEBOUNCE_STATUS_S", "3"))

# ==================== CLOUDFLARE DDNS ====================
CF_DDNS_ENABLED = _env_bool("CF_DDNS_ENABLED", False)
CF_API_TOKEN = _env("CF_API_TOKEN", "")
CF_ZONE_ID = _env("CF_ZONE_ID", "")
CF_RECORD_NAME = _env("CF_RECORD_NAME", "")
CF_RECORD_PROXIED = _env_bool("CF_RECORD_PROXIED", False)
CF_RECORD_TTL = int(_env("CF_RECORD_TTL", "1"))  # 1 = "Auto" en Cloudflare
CF_CHECK_INTERVAL_S = int(_env("CF_CHECK_INTERVAL_S", "300"))

if CF_DDNS_ENABLED:
    for _name in ("CF_API_TOKEN", "CF_ZONE_ID", "CF_RECORD_NAME"):
        if not globals()[_name]:
            raise RuntimeError(
                f"CF_DDNS_ENABLED=true pero falta {_name} en el .env"
            )
