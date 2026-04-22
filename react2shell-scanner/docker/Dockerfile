# Multi-stage Dockerfile for react2shell-scanner
# Provides complete CVE-2025-55182 scanning toolkit with GitHub and GCP support

# Base stage: Install system dependencies and CLI tools
FROM python:3.11-slim AS base

# Install system packages
RUN apt-get update && apt-get install -y \
    curl \
    git \
    jq \
    gnupg \
    lsb-release \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Install Google Cloud SDK
RUN curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg | \
    gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | \
    tee /etc/apt/sources.list.d/google-cloud-sdk.list && \
    apt-get update && apt-get install -y google-cloud-cli && \
    rm -rf /var/lib/apt/lists/*

# Install GitHub CLI
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | \
    gpg --dearmor -o /usr/share/keyrings/githubcli-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | \
    tee /etc/apt/sources.list.d/github-cli.list > /dev/null && \
    apt-get update && apt-get install -y gh && \
    rm -rf /var/lib/apt/lists/*

# Application stage: Install Python dependencies and scanner toolkit
FROM base AS app

WORKDIR /opt/react2shell-scanner

# Copy requirements and install dependencies
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

# Copy scanner scripts and libraries
COPY *.py ./
COPY bin/ ./bin/
COPY lib/ ./lib/

# Make scripts executable
RUN chmod +x bin/*

# Add bin directory to PATH
ENV PATH="/opt/react2shell-scanner/bin:${PATH}"

# Create results directory
RUN mkdir -p /results

# Set working directory for scans
WORKDIR /results

# Default command: show help
CMD ["scan-all", "--help"]
