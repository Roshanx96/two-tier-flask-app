
# =====================================================
# Stage 1: Base Image
# =====================================================
FROM python:3.12-slim AS base

# Image metadata
LABEL maintainer="DevOps Team"
LABEL application="Flask MySQL Application"
LABEL version="2.0"
LABEL environment="production"

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Set working directory
WORKDIR /app

# =====================================================
# Stage 2: Install System Dependencies
# =====================================================
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    gcc \
    default-libmysqlclient-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

# =====================================================
# Stage 3: Install Python Dependencies
# =====================================================
COPY requirements.txt .

RUN pip install --upgrade pip && \
    pip install mysqlclient && \
    pip install -r requirements.txt

# =====================================================
# Stage 4: Copy Application Code
# =====================================================
COPY . .

# =====================================================
# Stage 5: Create Non-Root User
# =====================================================
RUN groupadd -g 1000 appgroup && \
    useradd -u 1000 -g appgroup -s /usr/sbin/nologin appuser && \
    chown -R appuser:appgroup /app

USER appuser

# =====================================================
# Stage 6: Application Configuration
# =====================================================
EXPOSE 5000

# Health check
HEALTHCHECK --interval=30s \
            --timeout=5s \
            --start-period=15s \
            --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5000/health', timeout=3)" || exit 1

# =====================================================
# Stage 7: Start Flask Application
# =====================================================
CMD ["python", "app.py"]
