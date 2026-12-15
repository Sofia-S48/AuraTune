#Import Python libraries to handle HTTP client requests (libraries explained in README and text files)
import os
import requests
from dotenv import load_dotenv
from pathlib import Path

#Set the reliable file path in order to resolve .env files (where API keys are)
BASE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(BASE_DIR / ".env")

#Set the API URL
FACEPP_API_URL = "https://api-us.faceplusplus.com/facepp/v3/detect"

# Reusable service function that sends an uploaded image to Face++ for expression analysis.
# The route layer validates the upload; this function handles credentials, the provider request,
# and conversion of the provider response into AuraTune's simpler response format.
#Reusable function that recieves an image file and connects to Face++ DetectAPI service
def analyze_face(image_file):
    """
        Receives an image file and sends it to Face++.
        Returns the detected facial expressions.
    """
    # Read the Face++ credentials from the backend environment file.
    api_key = os.getenv("TEST_API_KEY")
    api_secret = os.getenv("TEST_API_SECRET")

    if not api_key or not api_secret:
        raise ValueError("Face++ API credentials are missing.")

    # Request only the emotion attributes because AuraTune uses the dominant expression for personalization.
    #These are the attributes needed in a request according to the Detect service documentation
    # we're using in Face++.
    data = {
        "api_key": api_key,
        "api_secret": api_secret,
        "return_attributes": "emotion"
    }

    # FastAPI UploadFile uses .file and .content_type to get it's respective breakdown
    image_file.file.seek(0)

    #The first represents the original file name, the second the
    #underlying file object, and the third the MIME type like JPG
    files = {
        "image_file": (
            image_file.filename,
            image_file.file,
            image_file.content_type
        )
    }

    # Send the image to Face++ and limit how long the backend waits for the external service.
    response = requests.post(
        FACEPP_API_URL,
        data=data,
        files=files,
        timeout=30
    )

    #Checks the HTTP status code the request's response and raises an exception if it failed
    response.raise_for_status()
    result = response.json()

    #It may return an error due to the last function, so we check first before retrieving faces
    if "faces" not in result:
        raise ValueError("Invalid response received from Face++.")

    faces = result.get("faces", [])
    #Handle no faces found
    if not faces:
        return {
            "success": False,
            "message": "No face detected."
        }

    # Get the first detected face
    first_face = faces[0]
    # Select the emotion with the highest confidence score from the first detected face.
    emotions = first_face["attributes"]["emotion"]
    dominant_emotion = max(emotions, key=emotions.get)

    #The API returns an array of faces and emotions, but our app only needs
    #the dominant emotion of the first detected face (as the user is expected to take
    #a selfie with only them in frame).
    return {
        "success": True,
        "dominant_emotion": dominant_emotion
    }
