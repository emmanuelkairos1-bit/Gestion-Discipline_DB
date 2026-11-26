# -*- coding: utf-8 -*-
"""
database.py - Configuration SQLAlchemy
Don Bosco - Gestion Discipline 2026-2027
SQLite en local, PostgreSQL / Supabase en production (DATABASE_URL).
Un schema PostgreSQL dedie (DB_SCHEMA) isole l'application des autres tables.
"""

import os
import re

from flask_sqlalchemy import SQLAlchemy
from sqlalchemy import text

db = SQLAlchemy()


def init_db(app):
    db.init_app(app)
    with app.app_context():
        schema = os.environ.get('DB_SCHEMA', '').strip()
        uri = app.config.get('SQLALCHEMY_DATABASE_URI', '')
        if (
            schema and uri.startswith('postgresql')
            and re.fullmatch(r'[a-z_][a-z0-9_]*', schema)
        ):
            db.session.execute(text(f'CREATE SCHEMA IF NOT EXISTS "{schema}"'))
            db.session.commit()
        db.create_all()
