#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

# Check if required environment variables are set
if [ -z "$GITHUB_URL" ] || [ -z "$GITHUB_TOKEN" ]; then
    echo "Error: GITHUB_URL and GITHUB_TOKEN environment variables must be set."
    exit 1
fi

# Configure the GitHub Actions runner
if [ ! -f .runner ]; then
    echo "Configuring the GitHub Actions runner..."
    ./config.sh --url "$GITHUB_URL" --token "$GITHUB_TOKEN" --unattended --replace
fi

# Start the runner
echo "Starting the GitHub Actions runner..."
./run.sh