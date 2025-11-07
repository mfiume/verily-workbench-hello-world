#!/bin/bash

# Verily Workbench post-startup script
# This script runs after the container starts

set -e

echo "🚀 Starting Verily Workbench Hello World App..."

# Navigate to the app directory
cd /workspace/app

# Start the Node.js application in the foreground
echo "✅ Starting Hello World App on port 3000"
echo "📝 Application logs:"
echo ""
echo "🌐 Access your app at http://localhost:3000"
echo ""

# Run npm start in foreground (this keeps the container alive)
exec npm start
