from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware #-> Only needed for testing through the web browser if the apple device can connect to the server

from Routes.weather_routes import router as weather_router
from Routes.deezer_routes import router as deezer_router
from Routes.gemini_routes import router as gemini_router
from Routes.face_routes import router as face_router
from Routes.transcribe_routes import router as transcribe_router


# Create the FastAPI application (similar to initializing the Flask app with multiple blueprints)
# Create the central FastAPI application and provide its API documentation metadata.
app = FastAPI(
    title="AuraTune API",
    description="Backend API for the AuraTune music recommendation app",
    version="1.0.0"
)


# Register API routers (similar to adding multiple blueprints to a single Flask app)
# Adding a prefix to each router ensures that all routes within that router are grouped under a 
# common path.
# Mount each feature router under /api so the app has a consistent base path.
app.include_router(weather_router, prefix="/api")
app.include_router(deezer_router, prefix="/api")
app.include_router(gemini_router, prefix="/api")
app.include_router(face_router, prefix="/api")
app.include_router(transcribe_router, prefix="/api")


# Configure Cross-Origin Resource Sharing for browser-based testing clients.
# Native iOS URLSession requests do not rely on browser CORS enforcement.
app.add_middleware(
     CORSMiddleware,
     # Allow requests from any origin during development; restrict this for production.
     allow_origins=["*"], #native iOS apps using URLSession are not subject to browser CORS restrictions. CORS is mainly relevant if you also have a web frontend.
     allow_credentials=True, # However, due to the healthpoint endpoint in our server, testing connection through a web browser first requires this.
     # Allow the HTTP methods and request headers used by the API.
     allow_methods=["*"],
     allow_headers=["*"],
)


# Root endpoint (makes it easy to check if the APIs are running) when connecting to an external 
# apple device
# Simple root endpoint used to confirm that the backend server is responding.
@app.get("/")
def home():
    return {
        "message": "Welcome to AuraTune API!",
        "status": "running"
    }


# Health check 
# Lightweight health-check endpoint for confirming that the API is running.
@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "app": "AuraTune"
    }
