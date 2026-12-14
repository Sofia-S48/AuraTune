#Use fastAPI python libraries to get necessary tools to create an endpoint (route)
from fastapi import APIRouter, File, HTTPException, UploadFile
#Also requests for HTTP client requests
import requests
from APIs.face_service import analyze_face

#API router allows to add routes to a same FastAPI application in Main.py
#The prefix and tag define how the URL can look.
router = APIRouter(
    prefix="/face",
    tags=["Face"]
)

#Define the endpoint and method (post) 
@router.post("/analyze-expression")
#upoadFile tells FastAPI that the point expects and uploaded file
#File(None) tells it to recieve the file as a multipart form-data, but makes it optional
#  | works like a normal OR. Either it recieves a file or a multipart form-data 
# so swift needs to upload the photo as multipart/form-datal
def analyze_expression(image: UploadFile | None = File(None)):

    #Handle returned errors 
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
        #Try to ping the API using the services functions defined before
        result = analyze_face(image)
        return result

    #Handle exceptions that might be returned by the API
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
