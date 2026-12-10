#!/bin/sh
# Mac / Linux: run with   sh start.sh   (needs Python 3)
cd "$(dirname "$0")" || exit 1
URL=http://localhost:8765/
(sleep 1; open "$URL" 2>/dev/null || xdg-open "$URL" 2>/dev/null) &
echo "Game running at $URL - press Ctrl+C to stop."
exec python3 -m http.server 8765 --bind 127.0.0.1
