from flask import request

from . import config


def check_token():
    return request.headers.get("X-Relay-Token") == config.RELAY_TOKEN
