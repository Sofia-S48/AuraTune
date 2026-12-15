from fastapi import APIRouter

from APIs.weather_services import get_weather

# Group weather endpoints under the /weather URL prefix.
router = APIRouter(
    prefix="/weather",
    tags=["Weather"]
)


# Receive the user's coordinates and request current weather from the service layer.
@router.get("/")
async def weather(latitude: float, longitude: float):
    # The service performs the Open-Meteo request and formats the response for iOS.
    return await get_weather(latitude, longitude)
