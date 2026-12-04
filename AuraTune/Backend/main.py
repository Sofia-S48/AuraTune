
from fastapi import FastAPI
#from fastapi.middleware.cors import CORSMiddleware -> Explained below why we don't really need to activate this

from Routes.weather_routes import router as weather_router
from Routes.deezer_routes import router as deezer_router
from Routes.gemini_routes import router as gemini_router
from Routes.face_routes import router as face_router
from Routes.transcribe_routes import router as transcribe_router


# Create the FastAPI application (similar to initializing the Flask app with multiple blueprints)
app = FastAPI(
    title="AuraTune API",
    description="Backend API for the AuraTune music recommendation app",
    version="1.0.0"
)


# Register API routers (similar to adding multiple blueprints to a single Flask app)
# Adding a prefix to each router ensures that all routes within that router are grouped under a 
# common path. Its just safer when deploying them, just for us to know the endpoints are all APIs
# For instance, our face analyzer would look like: POST .../api/face/analyze-expression
# This also already makes sure all the routes are available under the /api prefix
# when our swift services call them, so we don't have to worry about the individual route paths.
app.include_router(weather_router, prefix="/api")
app.include_router(deezer_router, prefix="/api")
app.include_router(gemini_router, prefix="/api")
app.include_router(face_router, prefix="/api")
app.include_router(transcribe_router, prefix="/api")


#app.add_middleware(
    # CORSMiddleware,
    # allow_origins=["*"], native iOS apps using URLSession are not subject to browser CORS restrictions. CORS is mainly relevant if you also have a web frontend.
    # allow_credentials=True, This can be activated if we needed browser based entry, which we currently dont as we're using a swift application
    # allow_methods=["*"],
    # allow_headers=["*"],
#)


# Root endpoint (makes it easy to check if the APIs are running)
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
