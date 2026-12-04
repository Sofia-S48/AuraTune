import os
import json
from pathlib import Path

from dotenv import load_dotenv
from google import genai
from google.genai import types


BASE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(BASE_DIR / ".env")

MODEL_NAME = "gemini-3.8-flash"


def generate_songs(transcript, weather, emotion):
    """
    Receives a text prompt and generates song recommendations
    in JSON format, containing each song's artist and title.
    """

    api_key = os.getenv("GEMINI_API_KEY")

    if not api_key:
        raise ValueError("Gemini API key is missing.")

    client = genai.Client(api_key=api_key)

    prompt = f"""
    Spoken music preferences:
    {transcript}

    Weather:
    {weather}

    Detected facial expression:
    {emotion}

    Consider all filters to create the playlist without
    specifically fixating on one.

    Recommend up to 10 songs.

    Use real songs and artists only.
    """

    instructions = f"""
    You are a music recommendation assistant for AuraTune.

    Based on the user's request, recommend up to 10 songs.

    Consider the user's preferred:
    - Music genres
    - Mood
    - Favorite artists
    - Musical decades
    - Weather context

    Consider all filters together when generating recommendations.

    Return only songs that match the user's preferences.

    Return the results using exactly this JSON structure:

    {{
        "songs": [
            {{
                "artist": "Artist name",
                "title": "Song title"
            }}
        ]
    }}

    Do not include explanations, descriptions, or additional fields.
    Do not invent song titles or artist names.

    User's request:
    {prompt}
    """

    schema = {
        "type": "OBJECT",
        "properties": {
            "songs": {
                "type": "ARRAY",
                "items": {
                    "type": "OBJECT",
                    "properties": {
                        "artist": {"type": "STRING"},
                        "title": {"type": "STRING"}
                    },
                    "required": ["artist", "title"]
                }
            }
        },
        "required": ["songs"]
    }

    response = client.models.generate_content(
        model=MODEL_NAME,
        contents=instructions,
        config=types.GenerateContentConfig(
            response_mime_type="application/json",
            response_json_schema=schema
        )
    )

    result = json.loads(response.text)

    return result
