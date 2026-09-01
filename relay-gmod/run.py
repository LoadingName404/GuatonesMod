#!/usr/bin/env python3
"""
Servicio unico para el servidor de GMod:
  - /tts      -> Piper TTS (con cache), guarda el .ogg en el FastDL
  - /webhook  -> Relay de Discord (bans, conexiones, status, rondas) + VPN check

Escucha SOLO en 127.0.0.1. Apache es el unico que lo expone a internet
(via relay.guatonesmod.cl), agregando TLS y filtrando rutas.

Uso: python3 run.py
"""
from app import config, create_app

app = create_app()

if __name__ == "__main__":
    print(f"[Relay] Escuchando en {config.LISTEN_HOST}:{config.LISTEN_PORT}")
    print("[Relay] Canales:", ", ".join(config.WEBHOOKS.keys()))
    app.run(host=config.LISTEN_HOST, port=config.LISTEN_PORT, threaded=True)
