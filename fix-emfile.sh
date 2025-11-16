#!/bin/bash
# Fix "EMFILE: too many open files" error on macOS
# Run this before npm run dev

echo "🔧 Fixing EMFILE error..."

# Check current limit
CURRENT=$(ulimit -n)
echo "📊 Current file descriptor limit: $CURRENT"

# Set temporary limit for this session
ulimit -n 10240
NEW=$(ulimit -n)
echo "✅ New limit: $NEW"

# Provide instructions for permanent fix
if [ $CURRENT -lt 10240 ]; then
    echo ""
    echo "⚠️  This fix is temporary (current terminal session only)"
    echo ""
    echo "For a PERMANENT fix, add this to your ~/.zshrc:"
    echo ""
    echo "    ulimit -n 10240"
    echo ""
    echo "Then run: source ~/.zshrc"
    echo ""
fi

# Start dev server
echo ""
echo "🚀 Starting dev server..."
npm run dev
