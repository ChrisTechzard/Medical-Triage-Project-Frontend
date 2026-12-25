# AI Triage and Safety System
## Backend Documentation

### 1. Project Overview

The AI Triage and Safety System is a healthcare software prototype designed to collect patient symptom information, organize symptoms using AI, identify configured emergency warning signs, and provide preliminary care pathways.

The backend is developed using Python and FastAPI, with Google Gemini providing AI-powered symptom summarization.

### 2. Technologies Used

- Python – Backend programming language.
- FastAPI – API development framework.
- Pydantic – Patient information validation.
- Google Gemini API – AI symptom summarization.
- Pytest – Automated testing.
- Uvicorn – Application server.

### 3. Backend Components

**Symptom Checker**
- Receives patient symptoms.
- Organizes symptom information.
- Collects symptom duration and severity.

**Emergency Detection**
- Checks symptoms against configured emergency warning signs.
- Returns detected warning signs.
- Prioritizes emergency warnings.

**AI Symptom Summarization**
- Uses Gemini to summarize patient information.
- Identifies missing information.
- Does not provide diagnoses or prescribe medication.

**Triage Classification**
- Supports emergency, urgent, GP and assessment-required pathways.
- Uses supplied assessment flags to determine the preliminary pathway.

**First-Aid Guidance**
- Retrieves approved first-aid information.
- Does not generate unverified first-aid instructions.

**Safety Guardrails**
- Applies basic safety checks.
- Blocks responses when an emergency is detected.
- Rejects empty responses and certain prohibited response categories.

### 4. API Information

The backend exposes the following endpoints:

**GET /**
- Checks whether the backend application is running.

**POST /triage**
- Receives patient information.
- Processes symptoms.
- Generates an AI summary.
- Checks configured emergency warning signs.
- Determines a preliminary care pathway.
- Returns the combined results.

### 5. Patient Request Format

The `/triage` endpoint accepts JSON in the following format:

{
  "age": 25,
  "age_unit": "years",
  "symptoms": ["headache", "dizziness"],
  "duration": "2 hours",
  "severity": "moderate",
  "condition": null
}

Required fields:
- age
- age_unit
- symptoms

Optional fields:
- duration
- severity
- condition

Supported age units:
- days
- months
- years

The system accepts patients of all ages.

### 6. API Response

The API returns:

- patient_information
- ai_summary
- red_flag_assessment
- care_pathway
- first_aid_guidance
- safety_check

### 7. Running the Backend

Activate the virtual environment:

.\venv\Scripts\Activate.ps1

Start the application:

uvicorn main:app --reload

The backend runs locally at:

http://127.0.0.1:8000

Interactive API documentation:

http://127.0.0.1:8000/docs

### 8. Running Automated Tests

Execute:

python -m pytest tests/ -v

This runs the automated tests for the backend components.

### 9. Environment Configuration

The project uses a `.env` file to store the Gemini API key.

Example:

GEMINI_API_KEY=your_api_key

The `.env` file must not be uploaded publicly or committed to GitHub.

### 10. Important Safety Limitations

This application is an academic prototype and has not been clinically validated.

Its configured emergency warning signs are demonstration rules, not a complete emergency detection system.

Clinical triage decisions, emergency warning signs and first-aid instructions require authoritative clinical protocols and qualified professional review.

The system must not be used as a substitute for professional medical assessment or emergency services.