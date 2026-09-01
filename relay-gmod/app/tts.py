"""
Ruta /tts: genera audio con Piper (con cache en disco) y lo deja en el FastDL
para que GMod lo sirva a los clientes como .ogg.
"""
import hashlib
import os
import subprocess
import threading

from flask import Blueprint, jsonify, request

from . import config
from .auth import check_token

bp = Blueprint("tts", __name__)

os.makedirs(config.FASTDL_TTS_DIR, exist_ok=True)
piper_lock = threading.Lock()  # serializa las llamadas a piper para no saturar CPU


def sanitize_text(text: str) -> str:
    text = text.strip()
    text = text.replace("\n", " ").replace("\r", " ")
    if len(text) > config.MAX_TEXT_LEN:
        text = text[:config.MAX_TEXT_LEN]
    return text


def normalize_for_cache(text: str) -> str:
    return " ".join(text.lower().split())


def make_basename(voice_id: str, text: str) -> str:
    norm = normalize_for_cache(text)
    h = hashlib.sha1(f"{voice_id}:{norm}".encode("utf-8")).hexdigest()[:16]
    return f"tts_{voice_id}_{h}"


@bp.route("/tts", methods=["POST"])
def tts():
    if not check_token():
        return jsonify({"ok": False, "error": "forbidden"}), 403

    data = request.get_json(force=True, silent=True) or {}
    text = sanitize_text(str(data.get("text", "")))
    steamid = str(data.get("steamid", "unknown"))
    voice_id = str(data.get("voice", ""))

    if not text:
        return jsonify({"ok": False, "error": "empty_text"}), 400

    voice = config.VOICES.get(voice_id)
    if not voice:
        print(f"[TTS] voz desconocida ({steamid}): {voice_id!r}")
        return jsonify({"ok": False, "error": "unknown_voice"}), 400

    base_name = make_basename(voice_id, text)
    wav_path = os.path.join(config.FASTDL_TTS_DIR, base_name + ".wav")
    ogg_path = os.path.join(config.FASTDL_TTS_DIR, base_name + ".ogg")

    if os.path.exists(ogg_path):
        try:
            os.utime(ogg_path, None)
        except OSError:
            pass
        print(f"[TTS] cache HIT ({steamid}, {voice_id}): {text!r} -> {base_name}.ogg")
        return jsonify({"ok": True, "filename": base_name + ".ogg", "cached": True})

    print(f"[TTS] cache MISS ({steamid}, {voice_id}): {text!r} -> generando {base_name}.ogg")

    try:
        with piper_lock:
            if os.path.exists(ogg_path):
                return jsonify({"ok": True, "filename": base_name + ".ogg", "cached": True})

            proc = subprocess.run(
                [config.PIPER_BIN, "--model", voice["model"], "--output_file", wav_path],
                input=text.encode("utf-8"),
                stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=30,
            )
            if proc.returncode != 0:
                return jsonify({"ok": False, "error": "piper_failed",
                                 "detail": proc.stderr.decode(errors="ignore")}), 500

            conv = subprocess.run(
                [config.FFMPEG_BIN, "-y", "-i", wav_path, "-c:a", "libvorbis", "-q:a", "4", ogg_path],
                stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=30,
            )
            if conv.returncode != 0:
                return jsonify({"ok": False, "error": "ffmpeg_failed",
                                 "detail": conv.stderr.decode(errors="ignore")}), 500
    except subprocess.TimeoutExpired:
        return jsonify({"ok": False, "error": "timeout"}), 500
    finally:
        if os.path.exists(wav_path):
            try:
                os.remove(wav_path)
            except OSError:
                pass

    return jsonify({"ok": True, "filename": base_name + ".ogg", "cached": False})
