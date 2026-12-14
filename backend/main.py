"""Events API — a small FastAPI backend for the Flutter Events app.

Run locally:
    pip install -r requirements.txt
    uvicorn main:app --reload --host 0.0.0.0 --port 8000

Docs: http://localhost:8000/docs
"""

from datetime import datetime
from typing import List, Optional

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

app = FastAPI(title="Events API", version="1.0.0")

# CORS: required so the Flutter *web* build (a different origin) can call the API.
# For production, replace "*" with your GitHub Pages URL,
# e.g. "https://ali-abdulqawi.github.io".
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


class EventIn(BaseModel):
    title: str = Field(..., min_length=3, max_length=100)
    description: str = Field("", max_length=1000)
    location: str = Field(..., min_length=2, max_length=100)
    date: datetime


class Event(EventIn):
    id: int


# In-memory storage, seeded with sample data.
# Note: free hosts restart the server often, so added events reset — fine for a demo.
_events: List[Event] = [
    Event(
        id=1,
        title="Intro to n8n Automation",
        description="Hands-on workshop: build your first automated workflow "
        "connecting forms, email and Google Sheets.",
        location="Jeddah",
        date=datetime(2027, 1, 10, 18, 0),
    ),
    Event(
        id=2,
        title="Python for Data Analysis",
        description="Learn pandas basics by cleaning and analysing a real "
        "open dataset step by step.",
        location="Online",
        date=datetime(2027, 1, 17, 19, 30),
    ),
    Event(
        id=3,
        title="Building AI Agents with FastAPI",
        description="Wrap an LLM in a clean REST API, add validation with "
        "Pydantic and deploy it for free.",
        location="Makkah",
        date=datetime(2027, 1, 24, 17, 0),
    ),
    Event(
        id=4,
        title="ورشة: مقدمة في الذكاء الاصطناعي",
        description="ورشة تعريفية باللغة العربية عن أساسيات الذكاء الاصطناعي "
        "واستخداماته في العمل اليومي.",
        location="جدة",
        date=datetime(2027, 2, 2, 20, 0),
    ),
]


@app.get("/")
def root():
    return {"status": "ok", "docs": "/docs"}


@app.get("/events", response_model=List[Event])
def list_events(q: Optional[str] = None):
    """Return all events sorted by date. Optional ?q= filters by title/location."""
    items = _events
    if q:
        needle = q.lower()
        items = [
            e for e in items
            if needle in e.title.lower() or needle in e.location.lower()
        ]
    return sorted(items, key=lambda e: e.date)


@app.get("/events/{event_id}", response_model=Event)
def get_event(event_id: int):
    for e in _events:
        if e.id == event_id:
            return e
    raise HTTPException(status_code=404, detail="Event not found")


@app.post("/events", response_model=Event, status_code=201)
def create_event(payload: EventIn):
    new_id = max((e.id for e in _events), default=0) + 1
    event = Event(id=new_id, **payload.model_dump())
    _events.append(event)
    return event
