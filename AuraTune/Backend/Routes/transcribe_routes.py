
from fastapi import APIRouter, File, HTTPException, UploadFile

from APIs.transcribe_service import transcribe_audio


router = APIRouter(
    prefix="/transcribe",
    tags=["Transcription"]
)


@router.post("/transcribe-audio")
def transcribe(audio: UploadFile | None = File(None)):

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

    try:
        result = transcribe_audio(audio)
        return result

    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error)
        )

    except Exception as error:
        print("Transcription error:", error)

        raise HTTPException(
            status_code=500,
            detail="Could not transcribe audio."
        )
