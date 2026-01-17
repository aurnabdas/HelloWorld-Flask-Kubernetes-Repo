# Use a small Python base
FROM python:3.11-slim

# Avoid buffering and create a non-root user
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .
EXPOSE 8080

# Run the app
CMD ["python", "hello.py"]
