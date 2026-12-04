from fastapi import APIRouter, File, HTTPException, UploadFile
import requests
from APIs.face_service import analyze_face

router = APIRouter(
    prefix="/face",
    tags=["Face"]
)


@router.post("/analyze-expression")
#uploadFile tells FastAPI that the nedpoint expects and uploaded file
# and File(None) tells it to recieve the file as a multipart form-data, but makes it optional
# | works like a normal or. Either it recieves a file or a multipart form-data
# so swift needs to upload the photo as multipart/form-data
def analyze_expression(image: UploadFile | None = File(None)):

    if image is None:
        raise HTTPException(
            status_code=400,
            detail="No image was provided."
        )

    if not image.filename:
        raise HTTPException(
            status_code=400,
            detail="No image was selected."
        )

    try:
        result = analyze_face(image)
        return result

    except requests.exceptions.RequestException as error:
        raise HTTPException(
            status_code=502,
            detail="Face++ request failed."
        ) from error

    except ValueError as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        ) from error
