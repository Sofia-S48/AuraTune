from flask import Blueprint, Flask, app, request, jsonify
import requests
from Service import analyze_face

#Using blueprints because we just need 1 flask app but we have the endpoints in multiple files, so we can register the blueprints in the main app file
face_bp = Blueprint("face", __name__)
#its like using app = Flask(__name__) if we had a single file

@face_bp.route("/analyze-expression", methods=["POST"])
def analyze_expression():

    # Check whether Swift uploaded an image.
    if "image" not in request.files:
        return jsonify({
            "success": False,
            "message": "No image was provided."
        }), 400

    image = request.files["image"]

    if image.filename == "":
        return jsonify({
            "success": False,
            "message": "No image was selected."
        }), 400

    try:
        result = analyze_face(image)
        return jsonify(result), 200

    except requests.exceptions.RequestException as error:
        return jsonify({
            "success": False,
            "message": "Face++ request failed."
        }), 502

    except ValueError as error:
        return jsonify({
            "success": False,
            "message": str(error)
        }), 500

if __name__ == "__main__":
    app.run(debug=True)