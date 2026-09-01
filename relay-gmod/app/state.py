"""
Persistencia en disco del id del mensaje de Discord para canales "persistentes"
(por ahora solo "status", que se edita en vez de mandar un mensaje nuevo cada vez).
"""
import json
import os
import threading

from . import config

message_ids = {}
message_ids_lock = threading.Lock()


def _load_all():
    for key, path in config.STATE_FILES.items():
        if os.path.exists(path):
            try:
                with open(path) as f:
                    message_ids[key] = json.load(f).get("id")
            except Exception:
                pass


def save_message_id(key, msg_id):
    path = config.STATE_FILES.get(key)
    if not path:
        return
    with open(path, "w") as f:
        json.dump({"id": msg_id}, f)


_load_all()
