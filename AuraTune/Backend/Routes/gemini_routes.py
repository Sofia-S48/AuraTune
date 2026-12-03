from flask import  request, jsonify, Blueprint
from APIs.gemini_service import generate_songs

#Using blueprints because we just need 1 flask app but we have the endpoints in multiple files, so we can register the blueprints in the main app file
gemini_bp = Blueprint("gemini", __name__)
#its like using app = Flask(__name__) if we had a single file

@gemini_bp.route("/generate-songs", methods=["POST"])
def generate_song_recommendations():

    data = request.get_json()

    if not data or "prompt" not in data:
        return jsonify({
            "success": False,
            "message": "A prompt is required."
        }), 400

    try:
        result = generate_songs(data["prompt"])

        return jsonify({
            "success": True,
            "data": result
        }), 200

    except ValueError as error:
        return jsonify({
            "success": False,
            "message": str(error)
        }), 400

    except Exception as error:
        print("Gemini error:", error)

        return jsonify({
            "success": False,
            "message": "Could not generate song recommendations."
        }), 500
