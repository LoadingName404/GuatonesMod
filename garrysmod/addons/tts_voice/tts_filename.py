#!/usr/bin/env python3
"""
Calcula el nombre de archivo .ogg que el relay (relay-gmod/app/tts.py)
le va a asignar a un texto+voz dado, SIN tener que levantar el relay ni
leer su codigo. Util para dejar audios pre-generados a mano en
FASTDL_TTS_DIR sin que Piper los pise: si el .ogg con ese nombre ya
existe, tts.py lo trata como cache HIT y nunca genera nada nuevo
(ver app/tts.py, funcion make_basename + chequeo os.path.exists).

Reproduce EXACTAMENTE los mismos pasos que hace el relay antes de
hashear, en este orden:
  1. sv_tts.lua le hace string.Trim() al mensaje y lo trunca a
     MAX_TEXT_LEN caracteres (200 por defecto) ANTES de mandarlo.
  2. tts.py (sanitize_text) hace strip(), cambia \\n y \\r por espacio,
     y trunca a MAX_TEXT_LEN otra vez (por si el caller no lo hizo).
  3. tts.py (normalize_for_cache) pasa a minusculas y colapsa espacios
     multiples a uno solo.
  4. sha1(f"{voice_id}:{texto_normalizado}")[:16] -> nombre final:
     tts_<voice_id>_<hash>.ogg

Si cambias este algoritmo en relay-gmod/app/tts.py, actualiza este
script para que coincida (no importa el modulo real a proposito: este
script no depende de python-dotenv ni de variables de entorno del
relay, solo de la logica de hasheo).

Uso:
    python3 tts_filename.py <voice_id> <texto>
    python3 tts_filename.py --list

Ejemplos:
    python3 tts_filename.py es_ar_daniela "Hola, como estas?"
    python3 tts_filename.py jorge_loquendo "vos sos un capo"
"""
import argparse
import hashlib
import sys

MAX_TEXT_LEN = 200  # debe matchear MAX_TEXT_LEN del .env del relay (default 200)

# Copia de VOICES en relay-gmod/app/config.py, solo para listar/validar
# ids conocidos. Si agregas una voz nueva alla, agregala aca tambien
# (no rompe nada si te olvidas: --list solo queda desactualizado).
KNOWN_VOICES = {
    "es_es_sharvard": "Español (Sharvard)",
    "es_ar_daniela": "Español (Argentina, Daniela)",
    "jorge_loquendo": "Español (Loquendo, Jorge)",
    "juan_loquendo": "Español (Loquendo, Juan)",
    "hatsume_miku": "Español (Hatsume Miku)",
    "kasane_teto": "Español (Kasane Teto)",
}


def sanitize_text(text: str) -> str:
    text = text.strip()
    text = text.replace("\n", " ").replace("\r", " ")
    if len(text) > MAX_TEXT_LEN:
        text = text[:MAX_TEXT_LEN]
    return text


def normalize_for_cache(text: str) -> str:
    return " ".join(text.lower().split())


def make_basename(voice_id: str, text: str) -> str:
    norm = normalize_for_cache(text)
    h = hashlib.sha1(f"{voice_id}:{norm}".encode("utf-8")).hexdigest()[:16]
    return f"tts_{voice_id}_{h}"


def main():
    parser = argparse.ArgumentParser(
        description="Calcula el nombre .ogg que le tocaria a un texto+voz en el cache del TTS.")
    parser.add_argument("voice_id", nargs="?", help="Ej: es_ar_daniela, jorge_loquendo, ...")
    parser.add_argument("texto", nargs="*", help="Texto tal cual lo escribiria el jugador en el chat")
    parser.add_argument("--list", action="store_true", help="Lista los voice_id conocidos y sale")
    args = parser.parse_args()

    if args.list or not args.voice_id:
        print("Voces conocidas (mantener sincronizado con relay-gmod/app/config.py):")
        for vid, label in KNOWN_VOICES.items():
            print(f"  {vid:<20} {label}")
        if not args.voice_id:
            if not args.list:
                parser.print_usage()
            sys.exit(0 if args.list else 1)

    if not args.texto:
        print("Falta el texto. Uso: tts_filename.py <voice_id> <texto>", file=sys.stderr)
        sys.exit(1)

    voice_id = args.voice_id
    raw_text = " ".join(args.texto)

    if voice_id not in KNOWN_VOICES:
        print(f"[!] Aviso: '{voice_id}' no esta en la lista conocida de este script "
              f"(puede ser una voz nueva que aun no se agrego aca). Sigo igual.", file=sys.stderr)

    sanitized = sanitize_text(raw_text)
    if sanitized != raw_text:
        print(f"[!] Aviso: el texto se trunca/limpia antes de hashear -> {sanitized!r}", file=sys.stderr)

    basename = make_basename(voice_id, sanitized)

    print(f"voice_id: {voice_id}")
    print(f"texto (post sanitize): {sanitized!r}")
    print(f"texto (normalizado para hash): {normalize_for_cache(sanitized)!r}")
    print(f"archivo: {basename}.ogg")


if __name__ == "__main__":
    main()
