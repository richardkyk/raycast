#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Save screenshot to clipboard and desktop
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🤖

FILENAME="$HOME/Desktop/Screenshot-$(date "+%Y-%m-%d at %H.%M.%S a").png"

# Take interactive screenshot
screencapture -i "$FILENAME"

# If file exists, copy to clipboard
if [ -f "$FILENAME" ]; then
  osascript <<EOF
set theImage to (read POSIX file "$FILENAME" as «class PNGf»)
set the clipboard to theImage
EOF

echo "Screenshot saved and copied to clipboard."
fi

