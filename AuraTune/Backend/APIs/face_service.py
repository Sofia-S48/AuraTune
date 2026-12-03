
import os

import requests

from dotenv import load_dotenv
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent

load_dotenv(BASE_DIR / ".env")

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

    # These are the attributes needed according to the Detect API
    # we're using in Face++.

    data = {
        "api_key": api_key,
        "api_secret": api_secret,
        "return_attributes": "emotion"
    }

    # FastAPI UploadFile uses .file and .content_type.

    image_file.file.seek(0)

    files = {
        "image_file": (
            image_file.filename,
            image_file.file,
            image_file.content_type
        )
    }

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

        analyzed_faces.append({
            "dominant_emotion": dominant_emotion
        })

    return {
        "success": True,
        "faces": analyzed_faces
    }
