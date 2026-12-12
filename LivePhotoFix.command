#!/bin/sh
# Double-click me (macOS). Converts Live Photo exported videos in this
# folder and all subfolders. First run: right-click -> Open.
cd "$(dirname "$0")"
./live-photo-fix.sh .
echo ""
echo "按回车关掉 / Press Enter to close"
read _
