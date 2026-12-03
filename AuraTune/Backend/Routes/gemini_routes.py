
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from APIs.gemini_service import generate_songs

router = APIRouter(
    prefix="/gemini",
    tags=["Gemini"]
)


class GeminiRequest(BaseModel):
    prompt: str


@router.post("/generate-songs")
def generate_song_recommendations(request: GeminiRequest):

    if not request.prompt.strip():
        raise HTTPException(
            status_code=400,
            detail="A prompt is required."
        )

    try:
        result = generate_songs(request.prompt)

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
        print("Gemini error:", error)

        raise HTTPException(
            status_code=500,
            detail="Could not generate song recommendations."
        )
