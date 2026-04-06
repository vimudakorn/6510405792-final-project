# Development Dockerfile
FROM python:3.10-slim

# Set working directory
WORKDIR /app

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    ENVIRONMENT=development \
    DEBUG=true \
    LOG_LEVEL=DEBUG

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    make \
    git \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements file
COPY requirements.txt .

# Install Python dependencies from requirements.txt
# Pre-install setuptools/wheel/numpy/scipy so lightfm can build.
# lightfm from PyPI fails with newer setuptools; install from git instead.
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir "setuptools<70" wheel "numpy<2.0" scipy && \
    grep -vE '^lightfm|^#.*[Ll]ightfm' requirements.txt > /tmp/requirements.txt && \
    pip install --no-cache-dir -r /tmp/requirements.txt && \
    pip install --no-cache-dir "git+https://github.com/lyst/lightfm.git#egg=lightfm"

# Copy application code
COPY app/ ./app/
COPY data/ ./data/

# Create directories for models if they don't exist
RUN mkdir -p models

# Expose port
EXPOSE 8000

# Command to run the application with hot reload
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]

