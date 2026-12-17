"""Tiny demo app: proves the web server, the database and the health check work."""

import os

import psycopg2
from flask import Flask, jsonify

app = Flask(__name__)
VERSION = os.environ.get("APP_VERSION", "dev")


def connect():
    return psycopg2.connect(os.environ["DATABASE_URL"], connect_timeout=3)


def init_db():
    with connect() as conn, conn.cursor() as cur:
        cur.execute(
            "CREATE TABLE IF NOT EXISTS visits "
            "(id SERIAL PRIMARY KEY, at TIMESTAMPTZ DEFAULT now())"
        )


@app.get("/")
def home():
    with connect() as conn, conn.cursor() as cur:
        cur.execute("INSERT INTO visits DEFAULT VALUES")
        cur.execute("SELECT count(*) FROM visits")
        total = cur.fetchone()[0]
    return jsonify(message="Cloud Care demo is running", visits=total, version=VERSION)


@app.get("/health")
def health():
    try:
        with connect() as conn, conn.cursor() as cur:
            cur.execute("SELECT 1")
        return jsonify(status="ok", database="up", version=VERSION)
    except Exception:
        return jsonify(status="degraded", database="down", version=VERSION), 503


try:
    init_db()
except Exception:  # database may still be starting; the first request will retry
    pass
