#!/usr/bin/env bash
cd "$(dirname "$0")"
if [ -f "desktop-java/LINKCTRL-Desktop.jar" ]; then
  exec java -jar "desktop-java/LINKCTRL-Desktop.jar"
elif [ -f "LINKCTRL-Desktop.jar" ]; then
  exec java -jar "LINKCTRL-Desktop.jar"
else
  echo "LINKCTRL-Desktop.jar not found."
  read -p "Press Enter to exit..."
fi
