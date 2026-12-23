@echo off
cd /d "%~dp0"
if exist "desktop-java\LINKCTRL-Desktop.jar" (
  start "" javaw -jar "desktop-java\LINKCTRL-Desktop.jar"
) else if exist "LINKCTRL-Desktop.jar" (
  start "" javaw -jar "LINKCTRL-Desktop.jar"
) else (
  echo LINKCTRL-Desktop.jar not found. Download release zip or keep repo files intact.
  pause
)
