#All other routes use the exact same logic. Refer to Face_routes.py for more detailed
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from APIs.gemini_service import generate_songs

# Group Gemini recommendation endpoints under the /gemini URL prefix.
router = APIRouter(
    prefix="/gemini",
    tags=["Gemini"]
)

#Use a temporary geminiRequest class (like the struct in swift to simulate the structure in the function)
#because swift is going to send a struct containing the weather/transcript/emotion.
class GeminiRequest(BaseModel):
    transcript: str
    weather: str
    emotion: str

#Create and endPoint for song generation with gemini
# Accept the user's voice transcript, weather conditions, and detected emotion.
@router.post("/generate-songs")
def generate_song_recommendations(request: GeminiRequest):

    #Same logic as other routes, handle incomplete requests and error responses
    # Validate each input so Gemini receives meaningful context for recommendations.
    if not request.transcript.strip():
        raise HTTPException(
            status_code=400,
            detail="The transcript cannot be empty."
        )

    if not request.weather.strip():
        raise HTTPException(
            status_code=400,
            detail="The weather cannot be empty."
        )

    if not request.emotion.strip():
        raise HTTPException(
            status_code=400,
            detail="The emotion cannot be empty."
        )

    # Delegate prompt construction and song generation to the Gemini service.
    try:
        #try service function and pass values
        result = generate_songs(
            request.transcript,
            request.weather,
            request.emotion
        )

        return {
            "success": True,
            "data": result
        }

    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error)
        )

    #Get/handle specific gemini errors due to the high demand case (because it's still a successfull response)
    except Exception as error:
        print("Gemini error:", repr(error))

        # Read the status code returned by the Gemini SDK.
        # Read the status code supplied by the Gemini SDK, when available.
        status_code = getattr(error, "code", None)

        try:
            status_code = int(status_code)
        except (TypeError, ValueError):
            status_code = None

        if status_code == 429:
            raise HTTPException(
                status_code=429,
                detail="Gemini is experiencing high demand or has reached its usage quota. Please try again later."
            )

        elif status_code == 503:
            raise HTTPException(
                status_code=503,
                detail="Gemini is temporarily unavailable due to high server demand. Please try again shortly."
            )

        else:
            raise HTTPException(
                status_code=502,
                detail="Gemini could not generate your playlist. Please try again."
            )
