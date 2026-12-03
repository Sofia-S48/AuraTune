
import os

import assemblyai as aai

from dotenv import load_dotenv
from pathlib import Path

# Load environment variables

BASE_DIR = Path(__file__).resolve().parent.parent

load_dotenv(BASE_DIR / ".env")


def transcribe_audio(audio_file):

    """
    Receives an uploaded audio file and converts speech into text
    using AssemblyAI.
    """

    # Get API key

    api_key = os.getenv("ASSEMBLYAI_API_KEY")

    if not api_key:
        raise ValueError("AssemblyAI API key is missing.")

    # Read audio file (FastAPI UploadFile)

    audio_file.file.seek(0)

    audio_bytes = audio_file.file.read()

    if not audio_bytes:
        raise ValueError("The audio file is empty.")

    # Configure AssemblyAI

    aai.settings.api_key = api_key

    # Create transcriber

    transcriber = aai.Transcriber()

    # Transcribe audio

    transcript = transcriber.transcribe(audio_bytes)

    # Check for transcription errors

    if transcript.status == aai.TranscriptStatus.error:
        raise RuntimeError(transcript.error)

    # Return transcription

    return {
        "success": True,
        "transcript": transcript.text
    }
