
# 1. Lightweight official Python runtime (smaller attack surface)
FROM python:3.11-slim

# 2. Set working directory inside the container
WORKDIR /app

# 3. Copy ONLY requirements first to maximize Docker Layer Caching
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 4. Copy application source code
COPY . .

# 5. Create a non-root user and grant ownership of /app
RUN useradd -m appuser && chown -R appuser:appuser /app
USER appuser

# 6. Document the listening port
EXPOSE 5000

# 7. Built-in container health check hitting Day 1's /health endpoint
HEALTHCHECK --interval=30s --timeout=3s \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:5000/health')" || exit 1

# 8. Start the Flask application
CMD ["python", "app.py"]

