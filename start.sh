#!/usr/bin/env bash
#  Serves the project folder to this computer only, so that the air situation
#  display can be opened in a browser. Stop it with Ctrl+C.

set -u

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
address="127.0.0.1"
port=8000

echo "Air situation display: http://$address:$port/hmi/"
exec python3 -m http.server "$port" --bind "$address" --directory "$root_dir"
