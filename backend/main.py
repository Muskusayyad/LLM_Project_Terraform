from flask import Flask, render_template, request
from llm_chat import generate_terraform_script
from git_util import push_to_github   # assumes you've put your git code in git_util.py
import os
from datetime import datetime

app = Flask(__name__)

@app.route("/")
def index():
    return render_template("index.html", generated=False, terraform_code="")

@app.route("/generate", methods=["POST"])
def generate():
    user_description = request.form.get("description", "")
    terraform_code = generate_terraform_script(user_description)

    # Save the script
    scripts_folder = os.path.join(os.path.dirname(__file__), "..", "generated_scripts")
    os.makedirs(scripts_folder, exist_ok=True)
    filename = f"terraform_{datetime.now().strftime('%Y%m%d_%H%M%S')}.tf"
    file_path = os.path.join(scripts_folder, filename)
    with open(file_path, "w") as file:
        file.write(terraform_code)

    # Push to GitHub repository (core logic)
    try:
        push_to_github(os.path.dirname(file_path))
    except Exception as e:
        print(f"Error pushing to GitHub: {e}")

    # Return page with reference to the generated script
    return render_template("index.html", generated=True, terraform_code=terraform_code, filename=filename)

if __name__ == "__main__":
    app.run(debug=True)
