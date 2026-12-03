from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from routes.weather_routes import router as weather_router
from routes.deezer_routes import router as deezer_router


# Create the FastAPI application
app = FastAPI(
    title="AuraTune API",
    description="Backend API for the AuraTune music recommendation app",
    version="1.0.0"
)


# Register API routers
app.include_router(weather_router)
app.include_router(deezer_router)


# Allow requests from our iOS app
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# Root endpoint
@app.get("/")
def home():
    return {
        "message": "Welcome to AuraTune API!",
        "status": "running"
    }


# Health check endpoint
@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "app": "AuraTune"
    }
