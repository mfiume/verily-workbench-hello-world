# Hello World App for Verily Workbench

A simple "Hello World" custom cloud application for [Verily Workbench](https://workbench.verily.com/) built using Node.js and Express.

## Overview

This is a minimal example of a custom cloud app that can be deployed to Verily Workbench. It demonstrates:

- ✅ Dev Container configuration (`.devcontainer.json`)
- ✅ Workbench-specific setup (`post-startup.sh`)
- ✅ Simple web application with API endpoints
- ✅ Health check endpoint
- ✅ Running on `app-network` with port forwarding

## Project Structure

```
verily-workbench-hello-world/
├── .devcontainer/
│   ├── devcontainer.json      # Dev container configuration
│   └── post-startup.sh         # Workbench startup script
├── app/
│   ├── package.json            # Node.js dependencies
│   ├── server.js               # Express server
│   └── public/
│       └── index.html          # Frontend HTML
├── docker-compose.yaml         # Docker Compose configuration (REQUIRED)
└── README.md
```

## Requirements

### Verily Workbench Requirements

According to [Verily Workbench documentation](https://support.workbench.verily.com/docs/guides/cloud_apps/cloud_app_types/custom/):

1. **Network Configuration**: The app must run on `app-network`
2. **Port Exposure**: App port must be exposed on `localhost`
3. **Dev Container**: Must have a `.devcontainer.json` configuration file

### Local Development Requirements

- Docker (for local testing with dev containers)
- Visual Studio Code with Dev Containers extension (optional)
- Node.js 20+ (if running outside containers)

## Configuration Files

### `.devcontainer/devcontainer.json`

The main configuration file for the custom app:

```json
{
  "name": "Hello World App for Verily Workbench",
  "dockerComposeFile": "../docker-compose.yaml",
  "service": "app",
  "workspaceFolder": "/workspace",
  "shutdownAction": "none",
  "remoteUser": "node",
  "forwardPorts": [3000],
  "postCreateCommand": "cd /workspace/app && npm install"
}
```

**Key settings:**
- `dockerComposeFile`: References the docker-compose configuration
- `service`: Specifies which service to use from docker-compose
- `workspaceFolder`: Sets the working directory to `/workspace`
- `shutdownAction`: Set to "none" for Workbench compatibility
- `forwardPorts`: Exposes port 3000 for the web app
- `postCreateCommand`: Installs dependencies when container is created

### `docker-compose.yaml`

Docker Compose configuration that defines the container setup:

```yaml
version: "2.4"
services:
  app:
    container_name: "application-server"
    image: "node:20-bullseye"
    restart: always
    volumes:
      - .:/workspace:cached
    ports:
      - "3000:3000"
    command: "/bin/bash /workspace/.devcontainer/post-startup.sh"
    networks:
      - app-network
    cap_add:
      - SYS_ADMIN
    devices:
      - /dev/fuse
    security_opt:
      - apparmor:unconfined
networks:
  app-network:
    external: true
```

**Key settings:**
- `container_name`: Must be `application-server` for Workbench
- `networks`: Connects to external `app-network`
- `cap_add`, `devices`, `security_opt`: Required for GCS FUSE filesystem access
- `command`: Runs the post-startup script to launch the app

### `.devcontainer/post-startup.sh`

Workbench-specific startup script that:
- Navigates to the app directory
- Starts the Node.js application in the foreground (using `exec npm start`)
- Keeps the container running
- Logs startup information

## Application Features

### Endpoints

1. **Main Page**: `http://localhost:3000/`
   - Interactive web interface
   - Real-time clock
   - API test button

2. **Health Check**: `http://localhost:3000/health`
   - Returns JSON with service status
   - Used for monitoring

3. **API Message**: `http://localhost:3000/api/message`
   - Returns greeting message
   - Example API endpoint

## Deployment to Verily Workbench

### ⚠️ Important: Public Repository Requirement

**Verily Workbench requires custom apps to be published to a PUBLIC Git repository.**

From the documentation:
> "Publish your dev container to a public Git repository"

### Steps to Deploy

1. **Create a Public GitHub Repository**
   ```bash
   # Initialize git repository
   cd /Users/mfiume/Development/verily-workbench-hello-world
   git init
   git add .
   git commit -m "Initial commit: Hello World app for Verily Workbench"

   # Create public repository on GitHub
   # Then push:
   git remote add origin https://github.com/YOUR_USERNAME/verily-workbench-hello-world.git
   git branch -M main
   git push -u origin main
   ```

2. **Add to Workbench**
   - In Verily Workbench UI, create a new app
   - Select "Custom" as the app type
   - Provide your repository URL: `https://github.com/YOUR_USERNAME/verily-workbench-hello-world`
   - Specify folder path: `.` (root folder contains `.devcontainer`)
   - Configure compute resources (CPUs, memory, autostop settings)

3. **Launch the App**
   - Once created, the app will be available workspace-wide
   - Click to launch the app
   - Access at `http://localhost:3000`

## Local Development

### Using Dev Containers (Recommended)

1. Open folder in VS Code with Dev Containers extension
2. Run "Dev Containers: Reopen in Container"
3. Container will build and install dependencies
4. App automatically starts via `post-startup.sh`

### Using Docker Directly

```bash
# Build container
cd /Users/mfiume/Development/verily-workbench-hello-world
docker build -t verily-hello-world .

# Run container
docker run -p 3000:3000 --network=app-network --name=application-server verily-hello-world
```

### Running Locally (Without Docker)

```bash
# Install dependencies
cd app
npm install

# Start server
npm start
```

Access at: `http://localhost:3000`

## Testing

### Health Check

```bash
curl http://localhost:3000/health
```

Expected response:
```json
{
  "status": "healthy",
  "service": "verily-workbench-hello-world",
  "timestamp": "2025-01-19T12:00:00.000Z"
}
```

### API Endpoint

```bash
curl http://localhost:3000/api/message
```

Expected response:
```json
{
  "message": "Hello from Verily Workbench!",
  "timestamp": "2025-01-19T12:00:00.000Z",
  "environment": "development"
}
```

## Customization

### Adding Dependencies

Edit `app/package.json`:

```json
{
  "dependencies": {
    "express": "^4.18.2",
    "your-package": "^1.0.0"
  }
}
```

Rebuild container or run `npm install` in the app directory.

### Adding Dev Container Features

Edit `.devcontainer/devcontainer.json`:

```json
{
  "features": {
    "ghcr.io/devcontainers/features/python:1": {},
    "ghcr.io/devcontainers/features/git:1": {}
  }
}
```

See [Dev Container Features](https://containers.dev/features) for available features.

### Changing Port

1. Update `app/server.js`: Change `PORT` constant
2. Update `.devcontainer/devcontainer.json`: Update `forwardPorts` array
3. Rebuild container

## Troubleshooting

### App Not Starting

Check logs:
```bash
cat /tmp/app.log
```

### Port Already in Use

Kill existing process:
```bash
lsof -ti:3000 | xargs kill -9
```

### Container Issues

Rebuild container:
```bash
# In VS Code
Dev Containers: Rebuild Container

# Or with Docker
docker rm -f application-server
docker build -t verily-hello-world .
```

## Resources

- [Verily Workbench Documentation](https://support.workbench.verily.com/docs/)
- [Custom Cloud Apps Guide](https://support.workbench.verily.com/docs/guides/cloud_apps/cloud_app_types/custom/)
- [Dev Containers Specification](https://containers.dev/)
- [Express.js Documentation](https://expressjs.com/)

## License

MIT

## Next Steps

1. ✅ Create public GitHub repository
2. ✅ Push code to repository
3. ✅ Add app to Verily Workbench
4. ✅ Launch and test

---

**Note**: Remember that custom apps in Verily Workbench require a public Git repository for deployment.
