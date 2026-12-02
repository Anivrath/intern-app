from fastapi.testclient import TestClient
from main import app

client = TestClient(app)


def test_health():
    r = client.get("/health")
    assert r.status_code == 200


def test_version():
    r = client.get("/version")
    assert r.status_code == 200
    assert "version" in r.json()


def test_predict():
    r = client.post("/predict", json={"value": 10})
    assert r.status_code == 200
    assert abs(r.json()["prediction"] - 21.0) < 0.01
