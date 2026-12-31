# Meal Mate Backend (FastAPI + SQLite)

## Setup & Run

```powershell
cd backend
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

- Interactive API docs: `http://localhost:8000/docs`
- SQLite database file: `backend/meal_mate.db` (WAL mode enabled)
- Run tests: `pytest`
