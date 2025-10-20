#!/bin/bash

# Verily Workbench post-startup script
# This script runs after the container starts

set -e

echo "🚀 Starting Verily Workbench Hello World App..."

# Navigate to the app directory
cd /workspace/app

# Start the Node.js application in the background
nohup npm start > /tmp/app.log 2>&1 &

echo "✅ Hello World App started on port 3000"
echo "📝 Logs available at /tmp/app.log"

# Print the app URL
echo ""
echo "🌐 Access your app at http://localhost:3000"
echo ""
