# Quick Start Guide

## For the Impatient

### 1. Test Locally (5 minutes)

```bash
cd /Users/mfiume/Development/verily-workbench-hello-world/app
npm install
npm start
```

Open: `http://localhost:3000`

### 2. Deploy to Workbench (15 minutes)

#### Step 1: Create Public GitHub Repository

⚠️ **IMPORTANT**: Verily Workbench requires a PUBLIC repository.

```bash
cd /Users/mfiume/Development/verily-workbench-hello-world

# Initialize git
git init
git add .
git commit -m "Initial commit: Hello World app for Verily Workbench"

# Create repository on GitHub (https://github.com/new)
# Make sure it's set to PUBLIC
# Then push:
git remote add origin https://github.com/YOUR_USERNAME/verily-workbench-hello-world.git
git branch -M main
git push -u origin main
```

#### Step 2: Add to Verily Workbench

1. Go to Verily Workbench UI
2. Navigate to your workspace
3. Click "Add App" or "Create Custom App"
4. Select "Custom" app type
5. Enter:
   - **Repository URL**: `https://github.com/YOUR_USERNAME/verily-workbench-hello-world`
   - **Folder Path**: `.` (or leave empty)
   - **Compute**: Select desired resources
6. Click "Create"

#### Step 3: Launch

1. Find your app in the workspace
2. Click "Launch" or "Start"
3. Wait for container to start (~2-3 minutes first time)
4. Access at `http://localhost:3000`

## What You'll See

### Main Page
- Animated "Hello World" greeting
- Real-time clock
- "Test API" button
- Service information

### Endpoints
- `/` - Main interface
- `/health` - Health check (JSON)
- `/api/message` - API test endpoint (JSON)

## Common Issues

### "Repository must be public"
- Go to GitHub repo settings
- Under "Danger Zone", click "Change visibility"
- Select "Make public"

### "App not starting"
Check logs in Workbench or locally:
```bash
cat /tmp/app.log
```

### "Port 3000 in use"
Kill the process:
```bash
lsof -ti:3000 | xargs kill -9
```

## Next Steps

1. Customize `app/server.js` - Add your own endpoints
2. Update `app/public/index.html` - Change the UI
3. Add features in `.devcontainer/devcontainer.json`
4. Add dependencies in `app/package.json`

## Need Help?

- See full [README.md](README.md) for detailed documentation
- Check [Verily Workbench Docs](https://support.workbench.verily.com/docs/)
- Review [Dev Containers Spec](https://containers.dev/)
