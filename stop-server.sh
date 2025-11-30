#!/bin/bash

# Stop Symfony Local Server Script
# Usage: ./stop-server.sh [port]

PORT=${1:-8000}

echo "🛑 Stopping Symfony development server on port $PORT..."

if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo "📍 Found process on port $PORT:"
    lsof -i :$PORT
    echo ""
    lsof -ti :$PORT | xargs kill -9 2>/dev/null
    echo "✅ Server stopped!"
else
    echo "ℹ️  No server running on port $PORT"
fi
