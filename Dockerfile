# Use the official Ubuntu base image
FROM ubuntu:20.04

# Set environment variables to avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# Install required dependencies, including those for adding the Docker repo
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    unzip \
    libicu-dev \
    libssl-dev \
    zlib1g-dev \
    python3 \
    python3-pip \
    docker.io \
    git \
    file \
    apt-transport-https \
    ca-certificates \
    gnupg \
    lsb-release \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Add Python to PATH
ENV PATH="/usr/bin:$PATH"

# # Verify installations
RUN python3 --version && pip3 --version && docker --version

# Create a non-root user and set up necessary directories and permissions
RUN useradd -m github-runner && \
    mkdir -p /home/github-runner/.local && \
    chown github-runner:github-runner /home/github-runner/.local && \
    usermod -aG docker github-runner

# --- START: Install Docker Compose V2 via apt ---
# Set up the Docker repository for AArch64 (ARM64) [1]
# This ensures apt can find the docker-compose-plugin
RUN install -m 0755 -d /etc/apt/keyrings && \
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg && \
    chmod a+r /etc/apt/keyrings/docker.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
    $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

# Update apt package index *again* after adding the Docker repository [1]
RUN apt-get update

# Install Docker Compose V2 plugin
RUN apt-get install -y docker-compose-plugin \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Verify Docker Compose V2 installation
RUN docker compose version
    # --- END: Install Docker Compose V2 ---

# Set up the working directory for the GitHub Actions runner in the user's home directory
WORKDIR /home/github-runner/actions-runner

# Download and extract the GitHub Actions runner for ARM64
RUN curl -o actions-runner-linux-arm64.tar.gz -L https://github.com/actions/runner/releases/download/v2.308.0/actions-runner-linux-arm64-2.308.0.tar.gz \
    && tar xzf actions-runner-linux-arm64.tar.gz \
    && rm actions-runner-linux-arm64.tar.gz

# Change ownership of the runner directory to the non-root user
RUN chown -R github-runner:github-runner /home/github-runner/actions-runner

# Copy the entrypoint script into the container
COPY entrypoint.sh /entrypoint.sh

# Make the entrypoint script executable
RUN chmod +x /entrypoint.sh

# Switch to the non-root user (all subsequent commands run as this user)
USER github-runner

# Set the PATH to include user-installed binaries (important for pip --user)
# Docker Compose plugin installed by apt should be automatically in PATH.
ENV PATH="/home/github-runner/.local/bin:$PATH"

# Set the entrypoint script
ENTRYPOINT ["/entrypoint.sh"]
