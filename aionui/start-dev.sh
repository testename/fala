#!/bin/bash
cd /home/runner/workspace/aionui
export PATH="/home/runner/workspace/aionui/bin:$PATH"

echo "[start-dev] Starting AionUI with compiled renderer (production build)..."
echo "[start-dev] Renderer: out/renderer/index.html"

# Start the main AionUI server (port 3000) using the compiled renderer
# NODE_ENV=production tells the server to serve static files from out/renderer/
ALLOW_REMOTE=true PORT=3000 NODE_ENV=production bun dist-server/server.mjs
