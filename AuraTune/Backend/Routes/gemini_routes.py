
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from APIs.gemini_service import generate_songs

router = APIRouter(
    prefix="/gemini",
    tags=["Gemini"]
)


class GeminiRequest(BaseModel):
    transcript: str
    weather: str
    emotion: str


@router.post("/generate-songs")
def generate_song_recommendations(request: GeminiRequest):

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

    try:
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

    except Exception as error:
        print("Gemini error:", repr(error))

        # Read the status code returned by the Gemini SDK.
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
