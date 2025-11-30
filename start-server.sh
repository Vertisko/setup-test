#!/bin/bash

# Start Symfony Local Server Script
# Usage: ./start-server.sh [port]

PORT=${1:-8000}
PROJECT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo "🚀 Starting Symfony development server..."
echo "📁 Project: $PROJECT_DIR"
echo "🌐 Port: $PORT"
echo ""

# Check if port is already in use
if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo "⚠️  Port $PORT is already in use!"
    echo "Running processes on port $PORT:"
    lsof -i :$PORT
    echo ""
    read -p "Kill existing process and restart? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "🔪 Killing process on port $PORT..."
        lsof -ti :$PORT | xargs kill -9 2>/dev/null
        sleep 1
    else
        echo "❌ Cancelled. Server not started."
        exit 1
    fi
fi

# Start PHP built-in server
echo "▶️  Starting PHP server on http://127.0.0.1:$PORT"
echo "📋 Logs will be displayed below. Press Ctrl+C to stop."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

cd "$PROJECT_DIR"
php -S 127.0.0.1:$PORT -t public/
