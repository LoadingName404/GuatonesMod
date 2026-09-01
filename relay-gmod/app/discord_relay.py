"""
Todo lo relacionado a mandar mensajes a Discord via webhooks:
  - send_to_discord: hace el POST/PATCH real, maneja rate limit y mensajes persistentes.
  - schedule_or_send: decide si el mensaje se batchea, se debounce, o se manda directo.
  - chunk_lines: parte listas de lineas en mensajes que no superen el limite de Discord.
"""
import threading

import requests

from . import config, state

_HEADERS = {"User-Agent": "GMod-Relay/1.0"}


def chunk_lines(lines, max_len=1900):
    chunks, current = [], ""
    for line in lines:
        if not current:
            current = line
        else:
            candidate = current + "\n" + line
            if len(candidate) > max_len:
                chunks.append(current)
                current = line
            else:
                current = candidate
    if current:
        chunks.append(current)
    return chunks


def send_to_discord(channel, payload, persistent=False):
    webhook_url = config.WEBHOOKS.get(channel)
    if not webhook_url or "TU_WEBHOOK" in webhook_url:
        print(f'[Relay] Webhook "{channel}" no configurado.')
        return

    with state.message_ids_lock:
        existing_id = state.message_ids.get(channel) if persistent else None

    if existing_id:
        try:
            r = requests.patch(f"{webhook_url}/messages/{existing_id}", json=payload,
                                headers=_HEADERS, timeout=10)
        except requests.RequestException as e:
            print(f'[Relay] Error PATCH "{channel}": {e}')
            return

        if r.status_code == 404:
            with state.message_ids_lock:
                state.message_ids[channel] = None
            send_to_discord(channel, payload, persistent)
            return
        if r.status_code == 429:
            _retry_after_rate_limit(r, channel, payload, persistent)
        return

    try:
        r = requests.post(f"{webhook_url}?wait=true", json=payload, headers=_HEADERS, timeout=10)
    except requests.RequestException as e:
        print(f'[Relay] Error POST "{channel}": {e}')
        return

    if r.status_code == 429:
        _retry_after_rate_limit(r, channel, payload, persistent)
        return

    if persistent:
        try:
            j = r.json()
            if j.get("id"):
                with state.message_ids_lock:
                    state.message_ids[channel] = j["id"]
                state.save_message_id(channel, j["id"])
        except Exception:
            pass


def _retry_after_rate_limit(response, channel, payload, persistent):
    retry = 1
    try:
        retry = response.json().get("retry_after", 1)
    except Exception:
        pass
    print(f'[Relay] Rate limit en "{channel}", reintentando en {retry}s')
    threading.Timer(retry, send_to_discord, args=(channel, payload, persistent)).start()


# ==================== batch / debounce ====================

batch_queues = {}
batch_lock = threading.Lock()
debounce_state = {}
debounce_lock = threading.Lock()


def flush_batch(channel):
    with batch_lock:
        q = batch_queues.get(channel)
        if not q or not q["lines"]:
            return
        lines, q["lines"], q["timer"] = q["lines"], [], None
    for chunk in chunk_lines(lines):
        send_to_discord(channel, {"content": chunk})


def schedule_or_send(channel, payload, persistent):
    if channel in config.BATCH_CHANNELS and payload.get("content"):
        with batch_lock:
            q = batch_queues.setdefault(channel, {"lines": [], "timer": None})
            q["lines"].append(payload["content"])
            if not q["timer"]:
                t = threading.Timer(config.BATCH_DELAY_S, flush_batch, args=(channel,))
                t.daemon = True
                q["timer"] = t
                t.start()
    elif persistent:
        with debounce_lock:
            old = debounce_state.get(channel)
            if old:
                old["timer"].cancel()

            def fire(ch=channel, p=payload):
                send_to_discord(ch, p, True)
                debounce_state.pop(ch, None)

            t = threading.Timer(config.DEBOUNCE_STATUS_S, fire)
            t.daemon = True
            debounce_state[channel] = {"timer": t, "payload": payload}
            t.start()
    else:
        threading.Thread(target=send_to_discord, args=(channel, payload, False), daemon=True).start()
