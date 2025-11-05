import os
from dotenv import load_dotenv
import google.generativeai as genai

# Load API key from .env file
load_dotenv()
API_KEY = os.getenv("GEMINI_API_KEY")

# Configure Gemini
genai.configure(api_key=API_KEY)


def generate_terraform_script(user_input):
    """
    Sends user description to Gemini and returns Terraform code.
    """

    prompt = f"""
You are an expert DevOps infrastructure engineer.
Write a Terraform script based on this request:

"{user_input}"

The script must be valid Terraform and contain correct resource blocks.
Do NOT explain anything. Only return Terraform code.
    """

    # Call Gemini API
    model = genai.GenerativeModel("gemini-2.5-pro")  # or gemini-2.5-flash
    response = model.generate_content(prompt)

    terraform_code = response.text.strip()

    # If Gemini returns empty or strange output, return fallback message
    if not terraform_code:
        terraform_code = f"# Failed to generate Terraform for: {user_input}"

    return terraform_code
