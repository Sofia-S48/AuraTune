#Same logic as Face_Service, refer to it for specific function/library definitions
import os
import json
from pathlib import Path

from dotenv import load_dotenv
#Built in functions needed from the previously downloaded SDK for Google Gemini API
from google import genai
from google.genai import types

#Connect to .env holding keys
BASE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(BASE_DIR / ".env")

#Instead of the link, we pass the version
MODEL_NAME = "gemini-3.8-flash"

# Reusable recommendation function. It combines the transcript from AssemblyAI,
# current weather from Open-Meteo, and the detected expression from Face++ into one prompt.
# Gemini returns structured song recommendations that the iOS app later matches through Deezer.
#Reusable function that recieves 3 inputs (which are the result of the API for Open-Meteo, AssemblyAI and Face++)
def generate_songs(transcript, weather, emotion):
    """
        Receives a text prompt and generates song recommendations in JSON format, containing each song's artist and title.
    """
    
    api_key = os.getenv("GEMINI_API_KEY")

    if not api_key:
        raise ValueError("Gemini API key is missing.")

    #Using Gemini's documentation and follow protocols, this is the way we assign the API key
    client = genai.Client(api_key=api_key)

    # Combine the three collected personalization signals into the user-context portion of the prompt.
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

    # Separate the assistant's output rules from the user's collected context.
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

    #Following Gemini API documentation, this is what it expects
    #in it's response_json_schema attribute if we want to define a return type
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

    # Ask Gemini to return JSON that follows the schema defined above.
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
