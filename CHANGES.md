# Changes Made to Fix Verily Workbench App

## Date: November 7, 2025

## Problem
The app was failing to start in Verily Workbench because it was not using the official devcontainer structure recommended by Verily.

## Root Cause
After reviewing the official Verily repository (https://github.com/verily-src/workbench-app-devcontainers), we discovered:

1. **Missing `docker-compose.yaml`**: The official template uses Docker Compose to configure containers
2. **Wrong `.devcontainer.json` structure**: Configuration was directly in devcontainer.json instead of referencing docker-compose
3. **Missing security settings**: Required Docker capabilities for GCS FUSE filesystem access were not configured

## Changes Made

### 1. Created `docker-compose.yaml` (NEW FILE)
**Location**: `/docker-compose.yaml`

Added Docker Compose configuration with:
- Container name: `application-server` (required by Workbench)
- Network: `app-network` (external network required by Workbench)
- Security settings for GCS FUSE access:
  - `cap_add: SYS_ADMIN`
  - `devices: /dev/fuse`
  - `security_opt: apparmor:unconfined`
- Volume mounting: Current directory to `/workspace`
- Port mapping: 3000:3000
- Command: Runs post-startup.sh script

### 2. Updated `.devcontainer/devcontainer.json`
**Changes**:
- Removed: `"image": "node:20-bullseye"`
- Removed: `"runArgs"` array with network and container name
- Removed: `"postStartCommand"`
- Added: `"dockerComposeFile": "../docker-compose.yaml"`
- Added: `"service": "app"`
- Added: `"workspaceFolder": "/workspace"`
- Added: `"shutdownAction": "none"`

**Before**:
```json
{
  "name": "Hello World App for Verily Workbench",
  "image": "node:20-bullseye",
  "runArgs": ["--network=app-network", "--name=application-server"],
  "forwardPorts": [3000],
  "postStartCommand": "/bin/bash /workspace/.devcontainer/post-startup.sh"
}
```

**After**:
```json
{
  "name": "Hello World App for Verily Workbench",
  "dockerComposeFile": "../docker-compose.yaml",
  "service": "app",
  "workspaceFolder": "/workspace",
  "shutdownAction": "none",
  "remoteUser": "node",
  "forwardPorts": [3000]
}
```

### 3. Updated `.devcontainer/post-startup.sh`
**Changes**:
- Changed from background execution (`nohup npm start &`) to foreground execution (`exec npm start`)
- Removed log file redirection (logs now go to stdout/stderr for Workbench to capture)
- Script now keeps container alive by running the app in foreground

**Before**:
```bash
nohup npm start > /tmp/app.log 2>&1 &
```

**After**:
```bash
exec npm start
```

### 4. Updated `README.md`
**Changes**:
- Added `docker-compose.yaml` to project structure
- Updated configuration documentation to reflect new structure
- Added docker-compose.yaml configuration section
- Updated post-startup.sh description

## Why These Changes Fix the Issue

### Official Verily Pattern
The official Verily Workbench devcontainer template uses a **hybrid approach**:
1. `.devcontainer.json` references a docker-compose file
2. `docker-compose.yaml` contains the actual container configuration
3. All network, security, and runtime settings are in docker-compose

### Security Settings
The GCS FUSE filesystem access requires specific Docker capabilities:
- `SYS_ADMIN`: System administration capabilities
- `/dev/fuse`: FUSE device access
- `apparmor:unconfined`: Relaxed security profile

These were **missing** in the original implementation and are **required** for Workbench apps to access cloud storage.

### Container Lifecycle
The `shutdownAction: "none"` and foreground execution ensure:
- Container doesn't shut down when dev container closes
- App stays running in Workbench environment
- Logs are properly captured by Workbench

## Verification

### Files Changed:
- ✅ Created: `docker-compose.yaml`
- ✅ Modified: `.devcontainer/devcontainer.json`
- ✅ Modified: `.devcontainer/post-startup.sh`
- ✅ Modified: `README.md`

### Configuration Verified:
- ✅ Container name: `application-server`
- ✅ Network: `app-network` (external)
- ✅ Port forwarding: 3000
- ✅ Security settings: `cap_add`, `devices`, `security_opt`
- ✅ Volume mounting: `.:/workspace:cached`
- ✅ Startup command: Runs post-startup.sh

## Next Steps

1. **Test Locally (Optional)**:
   ```bash
   cd /Users/mfiume/Development/verily-workbench-hello-world
   docker-compose up
   ```

2. **Commit Changes**:
   ```bash
   git add .
   git commit -m "Fix: Update to official Verily devcontainer structure with docker-compose"
   git push
   ```

3. **Deploy to Workbench**:
   - Update the app in Verily Workbench (it will pull the latest from your repo)
   - Or create a new app pointing to the updated repository
   - Launch and verify it starts correctly

## Reference
- Official Verily Repository: https://github.com/verily-src/workbench-app-devcontainers
- Advice from John Bates: "We transitioned our app model from Docker containers to development containers (devcontainers)"
- Template used: `src/jupyter-template` as reference for structure

## Support
If the app still has issues after these changes, the problem is likely:
- Repository visibility (must be public)
- Network configuration in Workbench environment
- Port conflicts
- App-specific startup issues (check logs in Workbench)
