import os
from flask import Flask, send_file
from flask_cors import CORS

# Configura la ruta de tu Excel
EXCEL_PATH = r"Lista de asistencia _may_ago 2025.xlsx"

app = Flask(_name_)
CORS(app)  # Permitir peticiones desde tu app Flutter

@app.route("/download/excel", methods=["GET"])
def download_excel():
    if not os.path.exists(EXCEL_PATH):
        return {"error": "El archivo Excel no existe"}, 404
    return send_file(EXCEL_PATH, as_attachment=True)

if _name_ == "_main_":
    # Cambia host a "0.0.0.0" si quieres acceder desde otro dispositivo en la red
    app.run(host="0.0.0.0", port=5001, debug=True)