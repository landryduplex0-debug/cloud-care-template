"""Tests run without a real database: the connection is replaced by a fake."""

import main
import pytest


class FakeCursor:
    def __init__(self, total=3):
        self.total = total

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        return False

    def execute(self, *args, **kwargs):
        return None

    def fetchone(self):
        return (self.total,)


class FakeConn:
    def __enter__(self):
        return self

    def __exit__(self, *exc):
        return False

    def cursor(self):
        return FakeCursor()


@pytest.fixture()
def client(monkeypatch):
    monkeypatch.setattr(main, "connect", lambda: FakeConn())
    return main.app.test_client()


def test_health_ok(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.get_json()["status"] == "ok"
    assert response.get_json()["database"] == "up"


def test_health_degraded_when_database_is_down(monkeypatch):
    def broken():
        raise RuntimeError("database down")

    monkeypatch.setattr(main, "connect", broken)
    response = main.app.test_client().get("/health")
    assert response.status_code == 503
    assert response.get_json()["status"] == "degraded"


def test_home_counts_visits(client):
    response = client.get("/")
    assert response.status_code == 200
    assert response.get_json()["visits"] == 3


def test_init_db_runs_with_a_connection(monkeypatch):
    monkeypatch.setattr(main, "connect", lambda: FakeConn())
    main.init_db()
