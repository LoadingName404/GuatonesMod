from flask import Flask

from . import cloudflare_ddns, config, vpn


def create_app():
    app = Flask(__name__)

    from .tts import bp as tts_bp
    from .webhook import bp as webhook_bp
    app.register_blueprint(tts_bp)
    app.register_blueprint(webhook_bp)

    vpn.start_cache_cleanup()
    cloudflare_ddns.start_ddns_loop()

    return app
