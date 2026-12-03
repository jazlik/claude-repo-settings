#!/usr/bin/env bash
# SessionStart: informs user about the possible modes and stated that deliver mode is default
cat <<'JSON'
{
  "systemMessage": "CURRENT MODE: Deliver (default). Other modes: /teacher-mode, /learn-mode",
  "hookSpecificOutput": {
    "hookEventName": "SessionStart",
    "additionalContext": "Working mode: Deliver (default). Do not present a mode menu or ask which mode to use; work per standing CLAUDE.md guidance. Switch only when the user invokes /teacher-mode or /learn-mode."
  }
}
JSON