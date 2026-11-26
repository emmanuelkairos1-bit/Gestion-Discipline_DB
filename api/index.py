# -*- coding: utf-8 -*-
"""Point d'entree WSGI pour le runtime Python de Vercel.

Vercel n'execute pas ``python app.py`` : il importe un callable WSGI nomme
``app`` depuis un fichier situe dans ``api/``. On ajoute la racine du projet
au ``sys.path`` pour que ``app.py``, ``templates/`` et ``static/`` soient
resolus exactement comme en local (voir ``includeFiles`` dans vercel.json).
"""

import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if ROOT not in sys.path:
    sys.path.insert(0, ROOT)

from app import app  # noqa: E402  (doit suivre la modification de sys.path)

__all__ = ['app']
