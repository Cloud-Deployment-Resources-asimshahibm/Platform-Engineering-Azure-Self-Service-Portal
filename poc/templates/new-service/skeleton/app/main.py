from fastapi import FastAPI

app = FastAPI(title="${{ values.name }}")


@app.get("/healthz")
def healthz() -> dict:
    return {"status": "ok"}


@app.get("/")
def index() -> dict:
    return {"service": "${{ values.name }}"}
