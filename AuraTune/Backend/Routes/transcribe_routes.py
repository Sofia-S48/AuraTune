from flask import request, jsonify, Blueprint
from APIs.transcribe_service import  transcribe_audio


#Using blueprints because we just need 1 flask app but we have the endpoints in multiple files, so we can register the blueprints in the main app file
transcribe_bp = Blueprint("transcribe", __name__)
#its like using app = Flask(__name__) if we had a single file

@transcribe_bp.route("/transcribe-audio", methods=["POST"])
def transcribe():

    if "audio" not in request.files:
        return jsonify({
            "success": False,
            "message": "No audio file was provided."
        }), 400

    audio = request.files["audio"]

    if audio.filename == "":
        return jsonify({
            "success": False,
            "message": "No audio file was selected."
        }), 400

    try:
        result = transcribe_audio(audio)
        return jsonify(result), 200

    except ValueError as error:
        return jsonify({
            "success": False,
            "message": str(error)
        }), 400

    except Exception as error:
        print("Transcription error:", error)

        return jsonify({
            "success": False,
            "message": "Could not transcribe audio."
        }), 500