# Production Dockerfile - Multi-stage build
FROM python:3.10-slim as builder

# Set working directory
WORKDIR /app

# Install build dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    make \
    git \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements and install dependencies
COPY requirements.txt .
# Pre-install setuptools/wheel/numpy/scipy; lightfm from PyPI fails, install from git
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir "setuptools<70" wheel "numpy<2.0" scipy && \
    grep -vE '^lightfm|^#.*[Ll]ightfm' requirements.txt > /tmp/requirements.txt && \
    pip install --no-cache-dir --user -r /tmp/requirements.txt && \
    pip install --no-cache-dir --user "git+https://github.com/lyst/lightfm.git#egg=lightfm"

# Production stage
FROM python:3.10-slim

# Set working directory
WORKDIR /app

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    ENVIRONMENT=production \
    DEBUG=false \
    LOG_LEVEL=INFO \
    WORKERS=4

# Install runtime dependencies only
RUN apt-get update && apt-get install -y \
    && rm -rf /var/lib/apt/lists/*

# Copy installed packages from builder
COPY --from=builder /root/.local /root/.local

# Create non-root user
RUN useradd -m -u 1000 appuser && \
    chown -R appuser:appuser /app

# Copy application code
COPY app/ ./app/
COPY data/ ./data/

# Create directories for models
RUN mkdir -p models && \
    chown -R appuser:appuser models

# Switch to non-root user
USER appuser

# Make sure scripts in .local are usable
ENV PATH=/root/.local/bin:$PATH

# Expose port
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')"

# Command to run the application with multiple workers
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "4"]

