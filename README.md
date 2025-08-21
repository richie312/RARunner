# RARunner
Raspberry action runner container

### Build and Run the Docker Image
    1. Create the Required Files
    Save the Dockerfile in a directory (e.g., github-runner/).
    Save the entrypoint.sh file in the same directory.
    2. Build the Docker Image
    Run the following command to build the Docker image:


    3. Run the Docker Container
    Run the container, passing the required environment variables (GITHUB_URL and GITHUB_TOKEN):

```
docker run -d \
--name github-runner \
-v /var/run/docker.sock:/var/run/docker.sock \
--group-add $(getent group docker | cut -d: -f3) \
--env-file /home/pi/projects/abstract/.env \
--network my_rasp_network \
--privileged \
-e GITHUB_URL=https://github.com/richie312/common_infra_python_abstraction_layer \
-e GITHUB_TOKEN=<token> \
richie31/github-actions-runner

```

    1 vulnerability
    Replace <owner> with your GitHub username or organization, <repo> with your repository name, and <your-token> with the token provided by GitHub when you add a new runner.

    4. Verify the Runner
    Go to your GitHub repository.
    Navigate to Settings > Actions > Runners.
    You should see the new runner listed as "Online."
    5. Stop and Restart the Runner
    To stop the container:

    To restart the container:

    6. Automatically Restart the Runner
    To ensure the container restarts automatically after a reboot or failure, use the --restart flag when running the container:

    Summary
    The Dockerfile installs all dependencies and sets up the GitHub Actions runner.
    The entrypoint.sh script configures and starts the runner when the container is run.
    You can build and run the container with the provided commands.