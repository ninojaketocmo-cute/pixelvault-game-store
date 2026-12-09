import subprocess
import os
from flask import Flask, request, jsonify, send_from_directory
from flask_cors import CORS

app = Flask(__name__, static_folder="../frontend", static_url_path="")
CORS(app)

COBOL_BIN = os.path.join(os.path.dirname(__file__), "checkout_engine")

PRODUCTS = [
    {"id": "G001", "name": "Elden Quest: Shadow Edition", "genre": "Action RPG", "price": 59.99, "stock": 15},
    {"id": "G002", "name": "Cyber Drift 2099", "genre": "Arcade Racing", "price": 29.99, "stock": 8},
    {"id": "G003", "name": "Hollow Knighthood", "genre": "Metroidvania", "price": 19.99, "stock": 25},
    {"id": "G004", "name": "Starfield Odyssey", "genre": "Sci-Fi Sim", "price": 69.99, "stock": 5},
]

@app.route("/")
def index():
    return send_from_directory(app.static_folder, "index.html")

@app.route("/api/products", methods=["GET"])
def get_products():
    return jsonify(PRODUCTS)

@app.route("/api/checkout", methods=["POST"])
def checkout():
    data = request.get_json()
    items = data.get("items", [])

    if not items:
        return jsonify({"status": "ERROR", "message": "No items selected."}), 400

    # Format payload for COBOL CLI: e.g., "G001:2,G003:1"
    cobol_arg = ",".join(f"{item['id']}:{item['qty']}" for item in items)

    try:
        result = subprocess.run(
            [COBOL_BIN, cobol_arg],
            capture_output=True,
            text=True,
            check=True
        )
        raw_output = result.stdout.strip()
        parts = raw_output.split("|")

        if parts[0] == "ERROR":
            return jsonify({"status": "ERROR", "message": parts[1], "raw_cobol": raw_output}), 400

        return jsonify({
            "status": "SUCCESS",
            "subtotal": parts[1],
            "discount": parts[2],
            "tax": parts[3],
            "grand_total": parts[4],
            "raw_cobol": raw_output
        })
    except Exception as e:
        return jsonify({"status": "ERROR", "message": str(e)}), 500

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)