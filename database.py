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
from sqlalchemy import MetaData, text


def schema_actif():
    """Renvoie le schema PostgreSQL a utiliser, ou None."""
    schema = os.environ.get('DB_SCHEMA', '').strip()
    base = (
        os.environ.get('DATABASE_URL', '') + ' ' +
        os.environ.get('DATABASE_URL_CANDIDATES', '')
    )
    postgres = 'postgresql' in base or 'postgres://' in base
    if postgres and re.fullmatch(r'[a-z_][a-z0-9_]*', schema):
        return schema
    return None


# Prefixer toutes les tables par le schema : insensible au search_path,
# donc compatible avec les poolers Supabase en mode session OU transaction.
_schema = schema_actif()
_metadata = MetaData(schema=_schema) if _schema else None
db = SQLAlchemy(metadata=_metadata) if _metadata else SQLAlchemy()


def init_db(app):
    db.init_app(app)
    with app.app_context():
        try:
            if _schema:
                db.session.execute(text(f'CREATE SCHEMA IF NOT EXISTS "{_schema}"'))
                db.session.commit()
            db.create_all()
        except Exception:
            db.session.rollback()
            raise
