#Same logic as Face_Service, refer to it for specific function/library definitions
import os

import assemblyai as aai

from dotenv import load_dotenv
from pathlib import Path

# Load environment variables like before, they contain the API keys
BASE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(BASE_DIR / ".env")

# Reusable service function that accepts the uploaded recording from the iOS app.
# It reads the audio bytes, submits them to AssemblyAI, and returns the transcript
# in the success/message structure expected by the iOS TranscriptionResponse model.
#Reusable function that recieves audio input from user
def transcribe_audio(audio_file):
    """
        Receives an uploaded audio file and converts speech into text using AssemblyAI.
    """
    
    # Get API key
    api_key = os.getenv("ASSEMBLYAI_API_KEY")

    if not api_key:
        raise ValueError("AssemblyAI API key is missing.")

    # Rewind the uploaded file before reading its complete contents into memory.
    audio_file.file.seek(0)
    audio_bytes = audio_file.file.read()

    if not audio_bytes:
        raise ValueError("The audio file is empty.")

    # Configure AssemblyAI key
    aai.settings.api_key = api_key

    # Create transcriber (similar to gemini_service built-in generate_content)
    transcriber = aai.Transcriber()

    # Submit the audio bytes to AssemblyAI and wait for the transcription result.
    transcript = transcriber.transcribe(audio_bytes)

    # Check for transcription errors
    if transcript.status == aai.TranscriptStatus.error:
        raise RuntimeError(transcript.error)

    # Return transcription
    return {
        "success": True,
        "transcript": transcript.text
    }
