import os
import requests
from dotenv import load_dotenv

load_dotenv()

FACEPP_API_URL = "https://api-us.faceplusplus.com/facepp/v3/detect"


def analyze_face(image_file):
    """
    Receives an image file and sends it to Face++.
    Returns the detected facial expressions.
    """

    api_key = os.getenv("TEST_API_KEY")
    api_secret = os.getenv("TEST_API_SECRET")

    if not api_key or not api_secret:
        raise ValueError("Face++ API credentials are missing.")

#This are the attributes needed according to the Detect API api we're using in Face++
#Specify the keys and what we want in return
    data = {
        "api_key": api_key,
        "api_secret": api_secret,
        "return_attributes": "emotion"
    }

#The files should be  'image bytes' which is also whats expected in the API documentation
    files = {
         "image_file": (
            image_file.filename,
            image_file.stream,
            image_file.mimetype
         )
    }

#Request the post action using the url, the data (keys and what we want to recieve)
#files which is the image, and the timeout !!!!!
    response = requests.post(
        FACEPP_API_URL,
        data=data,
        files=files,
        timeout=30
    )


    response.raise_for_status()

    result = response.json()
    faces = result.get("faces", [])

    if not faces:
        return {
            "success": False,
            "message": "No face detected."
        }

    analyzed_faces = []

    for face in faces:
        emotions = face["attributes"]["emotion"]

        dominant_emotion = max(emotions, key=emotions.get)

        # Face++ scores are on a 0–100 scale.
        #normalized_emotions = {
            #emotion: round(score / 100, 4)
            #for emotion, score in emotions.items()
        #}

        analyzed_faces.append({
            "dominant_emotion": dominant_emotion,
            #"emotions": normalized_emotions
        })

    return {
        "success": True,
        "faces": analyzed_faces
    }
