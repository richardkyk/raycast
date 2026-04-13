#!/bin/bash
# @raycast.schemaVersion 1
# @raycast.title AirDrop Clipboard
# @raycast.mode silent
# @raycast.icon 📡
# @raycast.packageName Utils

# Try to get a file path from the clipboard
CLIPBOARD_FILE=$(osascript -e '
    try
        set theFile to (the clipboard as «class furl»)
        POSIX path of theFile
    end try
' 2>/dev/null | xargs)

# Case 1: Real file on disk
if [ -n "$CLIPBOARD_FILE" ] && [ -e "$CLIPBOARD_FILE" ]; then
    echo "Sending file: $CLIPBOARD_FILE"
    airdrop "$CLIPBOARD_FILE"

# Case 2: Raw image data in clipboard (screenshots, copied images)
elif osascript -e 'the clipboard as «class PNGf»' &>/dev/null; then
    TMPFILE=$(mktemp /tmp/airdrop-$(date +%s).png)
    osascript -e "
        set imgData to the clipboard as «class PNGf»
        set fileRef to open for access POSIX file \"$TMPFILE\" with write permission
        write imgData to fileRef
        close access fileRef
    "
    echo "Sending clipboard image"
    airdrop "$TMPFILE"
    (sleep 30 && rm "$TMPFILE") &

# Case 3: Fall back to text
else
    TMPFILE=$(mktemp /tmp/airdrop-$(date +%s).txt)
    pbpaste > "$TMPFILE"
    echo "Sending clipboard text as file"
    airdrop "$TMPFILE"
    (sleep 30 && rm "$TMPFILE") &
fi
