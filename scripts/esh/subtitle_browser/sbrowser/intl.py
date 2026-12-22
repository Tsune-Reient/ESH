"""The window's texts in ESH's menu language (General > Menu language).

intl/<code>.json of ESH holds {"English text": "its translation"}; a text without a
translation stays in English, as in the rest of the script.
"""
import json
import os

_texts = {}


def load(code):
    global _texts
    _texts = {}
    if not code or code == "en":
        return
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "intl", code + ".json")
    try:
        with open(path, "r", encoding="utf-8") as f:
            d = json.load(f)
        _texts = d if isinstance(d, dict) else {}
    except (OSError, ValueError):
        pass


def tr(text):
    return _texts.get(text, text)


def texts():
    """Every text of the language in use (the window's page translates with them)."""
    return dict(_texts)
