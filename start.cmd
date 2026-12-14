@echo off
rem Double-click this to open the planner.
rem
rem It serves the folder on localhost and opens a browser there. Going through
rem localhost rather than opening index.html from disk is what makes automatic
rem backup to a file available: a page loaded as file:// gets an origin of its
rem own, and browsers withhold the file-writing API from it.
rem
rem Leave this window open while you use the planner. Closing it stops the
rem server; your data is in the browser, so nothing is lost by closing it.
cd /d "%~dp0"
node serve.js 8731 --open
if errorlevel 1 (
  echo.
  echo Could not start. Node.js is required: https://nodejs.org
  pause
)
