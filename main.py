import os

import joblib
from fastapi import FastAPI
from fastapi.responses import FileResponse
from pydantic import BaseModel

app = FastAPI(title="intern-app")

APP_VERSION = "2.0.3"

# Load the trained model once, when the app starts (not on every request).
model = joblib.load("model.joblib")

class PredictRequest(BaseModel):
    value: float

@app.get("/")
def index():
    return FileResponse("static/index.html")

@app.get("/health")
def health():
    return {"status": "ok"}

@app.get("/version")
def version():
    return {"version": APP_VERSION}

@app.get("/config")
def config():
    # Proves the secret was injected without ever revealing its value.
    secret = os.environ.get("APP_SECRET")
    return {"secret_loaded": secret is not None, "secret_length": len(secret) if secret else 0}

@app.post("/predict")
def predict(req: PredictRequest):
    prediction = float(model.predict([[req.value]])[0]) + 100
    return {"input": req.value, "prediction": prediction}
