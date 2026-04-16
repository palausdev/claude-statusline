# Claude Code Statusline

A custom status bar for [Claude Code](https://claude.ai/code) that shows real-time context window usage at a glance.

![statusline preview](https://github.com/palausdev/claude-statusline/raw/main/preview.png)

```
claude-sonnet-4-6 | session 42.3k | last 1.2k | ctx 38.1k/200.0k | 19% | ████░░░░░░░░░░░░░░░░
```

**What it shows:**
- Active model name (cyan)
- Total session tokens accumulated
- Last turn tokens (yellow)
- Context window used / total
- Usage percentage with color coding: green < 50%, yellow < 80%, red ≥ 80%
- Visual progress bar

---

## Requirements

- `jq` and `bc` must be installed
  ```bash
  # macOS
  brew install jq bc

  # Ubuntu/Debian
  sudo apt install jq bc

  # Fedora/RHEL
  sudo dnf install jq bc
  ```

---

## Manual Installation

**Step 1 — Copy the script:**
```bash
curl -fsSL https://raw.githubusercontent.com/palausdev/claude-statusline/main/statusline.sh \
  -o ~/.claude/statusline.sh
chmod +x ~/.claude/statusline.sh
```

**Step 2 — Update `~/.claude/settings.json`:**

If the file doesn't exist yet, create it:
```json
{
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/statusline.sh"
  }
}
```

If the file already exists, add (or replace) the `statusLine` key:
```json
{
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/statusline.sh"
  }
}
```

**Step 3 — Restart Claude Code.** The statusline will appear immediately.

---

## Install via Claude Code (prompt)

Open Claude Code and paste this prompt. Claude will download and configure everything automatically:

```
Please install this custom statusline for Claude Code:

1. Download the script:
   curl -fsSL https://raw.githubusercontent.com/palausdev/claude-statusline/main/statusline.sh -o ~/.claude/statusline.sh
   chmod +x ~/.claude/statusline.sh

2. Update ~/.claude/settings.json to add (merging with any existing content):
   {
     "statusLine": {
       "type": "command",
       "command": "bash ~/.claude/statusline.sh"
     }
   }

Make sure jq and bc are installed (brew install jq bc on macOS). Let me know when it's done.
```

---

## Uninstall

Remove the `statusLine` key from `~/.claude/settings.json` and optionally delete the script:
```bash
rm ~/.claude/statusline.sh
```
