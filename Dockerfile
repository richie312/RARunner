# Use the official Ubuntu base image
FROM ubuntu:20.04

# Set environment variables to avoid interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install required dependencies
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    unzip \
    libicu-dev \
    libssl-dev \
    zlib1g-dev \
    && apt-get clean

# Set up the working directory for the GitHub Actions runner
WORKDIR /home/github-runner/actions-runner

# Download and extract the GitHub Actions runner for ARM64
RUN curl -o actions-runner-linux-arm64.tar.gz -L https://github.com/actions/runner/releases/download/v2.308.0/actions-runner-linux-arm64-2.308.0.tar.gz \
    && tar xzf actions-runner-linux-arm64.tar.gz \
    && rm actions-runner-linux-arm64.tar.gz

# Create a non-root user
RUN useradd -m github-runner

# Set up the working directory for the GitHub Actions runner
WORKDIR /home/github-runner/actions-runner

# Change ownership of the runner directory to the non-root user
RUN chown -R github-runner:github-runner /home/github-runner/actions-runner

# Copy the entrypoint script into the container
COPY entrypoint.sh /entrypoint.sh

# Make the entrypoint script executable
RUN chmod +x /entrypoint.sh

# Switch to the non-root user
USER github-runner

# Set the entrypoint script
ENTRYPOINT ["/entrypoint.sh"]