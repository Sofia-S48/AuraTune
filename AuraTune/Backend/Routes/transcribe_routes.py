
from fastapi import APIRouter, File, HTTPException, UploadFile

from APIs.transcribe_service import transcribe_audio


# Group audio transcription endpoints under the /transcribe URL prefix.
router = APIRouter(
    prefix="/transcribe",
    tags=["Transcription"]
)


# Accept an uploaded audio file and return the transcription service's result.
@router.post("/transcribe-audio")
def transcribe(audio: UploadFile | None = File(None)):

    # Validate that the multipart request actually contains an uploaded file.
    if audio is None:
        raise HTTPException(
            status_code=400,
            detail="No audio file was provided."
        )

    if not audio.filename:
        raise HTTPException(
            status_code=400,
            detail="No audio file was selected."
        )

    # Pass the uploaded file to the transcription service for processing.
    try:
        result = transcribe_audio(audio)
        return result

    # Convert expected validation errors into a client-facing HTTP 400 response.
    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error)
        )

    # Return a generic server error if transcription fails unexpectedly.
    except Exception as error:
        print("Transcription error:", error)

        raise HTTPException(
            status_code=500,
            detail="Could not transcribe audio."
        )
