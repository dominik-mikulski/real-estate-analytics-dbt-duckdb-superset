import os

MAPBOX_API_KEY = os.environ.get("MAPBOX_API_KEY", "")
MAPBOX_STYLE = "https://basemaps.cartocdn.com/gl/positron-gl-style/style.json"
FEATURE_FLAGS = {"ENABLE_JAVASCRIPT_CONTROLS": True}

TALISMAN_CONFIG = {
    "content_security_policy": {
        "default-src": ["'self'"],
        "script-src": ["'self'", "'unsafe-eval'"],
        "style-src": ["'self'", "'unsafe-inline'", "api.mapbox.com", "*.mapbox.com", "*.cartocdn.com", "basemaps.cartocdn.com"],
        "img-src": ["'self'", "data:", "blob:", "*.mapbox.com", "*.cartocdn.com"],
        "worker-src": ["'self'", "blob:"],
        "connect-src": ["'self'", "*.mapbox.com", "events.mapbox.com", "*.cartocdn.com"],
        "font-src": ["'self'", "data:"],
    },
    "force_https": False,
}