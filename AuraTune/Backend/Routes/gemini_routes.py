from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from APIs.gemini_service import generate_songs

router = APIRouter(
    prefix="/gemini",
    tags=["Gemini"]
)


#Because we're sending a geminiRequest struct in services in swift, we need to tell
#Python what to do with that json it recieves and what it is, that's why we need this
#in this case, as that turns into the 3 different parameters
#Notice we use it as the parameter request
class GeminiRequest(BaseModel):
    transcript: str
    weather: str
    emotion: str


@router.post("/generate-songs")
def generate_song_recommendations(request: GeminiRequest):

#Check all fields contain the info needed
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
        #Call the function with the fields of the GeminiRequest obj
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
        print("Gemini error:", error)

        raise HTTPException(
            status_code=500,
            detail="Could not generate song recommendations."
        )