# Daily Collaboration Brief Tool 📋

A production-ready utility for **Thomas & Herbert (Clawdbot)** to generate beautiful daily collaboration reports with TODOs, git commits, and important file links.

## Features ✨

- **📝 TODO Aggregation** - Scan multiple repositories for TODOs, FIXMEs, and XXXs
- **💬 Git Activity Summary** - Display recent commits with contributors and branch info
- **📄 Important Files** - Highlight README, package.json, Makefile, and other key files
- **🎨 Color-Coded Output** - Beautiful, readable output with emojis and colors
- **🔧 Error Handling** - Gracefully handles missing directories and non-git repos
- **⚙️ Configurable** - Command-line options and config file support
- **📊 Logging Support** - Optional audit trail for tracking
- **⚡ Production-Ready** - Full error handling, exit codes, and documentation

## Installation

1. Clone or download the repository:
```bash
git clone https://github.com/tt2g89/openclaw-daily-collab-tools.git
cd openclaw-daily-collab-tools
```

2. Make the script executable:
```bash
chmod +x daily-collab-brief.sh
```

3. (Optional) Add to PATH:
```bash
sudo cp daily-collab-brief.sh /usr/local/bin/daily-collab-brief
```

## Quick Start

### Basic Usage

Generate a brief for the current directory:
```bash
./daily-collab-brief.sh
```

### Multiple Directories

Scan multiple projects at once:
```bash
./daily-collab-brief.sh ~/projects/app1 ~/projects/app2 ~/work/service
```

### With Options

```bash
# Show more commits (default: 5)
./daily-collab-brief.sh --max-commits 10 ~/projects

# Disable colors for piping
./daily-collab-brief.sh --no-color | tee report.txt

# Enable logging
./daily-collab-brief.sh --log ~/workspace

# Custom log file
./daily-collab-brief.sh --log-file ~/.collab.log ~/projects
```

### Dry Run Mode

Preview what would be scanned without executing:
```bash
./daily-collab-brief.sh --dry-run ~/projects
```

## Command-Line Options

```
--help              Show help message
--version           Display version information
--no-color          Disable colored output
--dry-run           Preview without executing
--log               Enable logging (uses /tmp/daily-collab-brief.log)
--log-file FILE     Specify custom log file path
--max-commits N     Maximum commits to display (default: 5)
--max-todos N       Maximum TODOs to display (default: 10)
--config FILE       Load settings from config file
```

## Configuration File

Create a `.collab.conf` file to persist settings:

```bash
# ~/.collab.conf
ENABLE_COLORS=true
MAX_COMMITS=10
MAX_TODOS=15
ENABLE_LOGGING=true
LOG_FILE="$HOME/.collab.log"
```

Then load it:
```bash
./daily-collab-brief.sh --config ~/.collab.conf ~/projects
```

## Example Output

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📋  DAILY COLLABORATION BRIEF
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

⏰  Generated: 2024-02-02 12:31:00 UTC

┌─ Directory (1/2): /home/thomas/projects/app1

📝  TODOs & Tasks
──────────────────────────────────────
  📝  src/app.js:42: TODO: Refactor authentication flow
  🔧  src/utils.js:15: FIXME: Handle edge case for null values
  ⚠️   src/api.js:88: XXX: CRITICAL: Security issue with input validation

💬  Git Activity
──────────────────────────────────────
  Repository: app1
  Branch: main
  Recent commits:
    💬 [a3f4d2e] Add new feature for user dashboard
    💬 [b1c2d3f] Fix typo in documentation
    💬 [e5f6g7h] Update dependencies
  Total commits: 156
  Last contributor: Thomas

📄  Important Files
──────────────────────────────────────
  📄  README.md
  📄  package.json
  📄  docker-compose.yml

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✅  Brief generation complete!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Use Cases

### 1. Daily Standup
```bash
# Generate briefing for the day
./daily-collab-brief.sh ~/projects/* > daily-standup.txt
```

### 2. Weekly Review
```bash
# Scan multiple services with more details
./daily-collab-brief.sh --max-commits 20 --max-todos 20 \
  ~/services/api ~/services/web ~/services/worker
```

### 3. CI/CD Integration
```bash
# Generate brief and send via Slack/Telegram
./daily-collab-brief.sh --no-color ~/workspace | slackcli --channel #daily-standup
```

### 4. Auditing
```bash
# Enable logging for compliance
./daily-collab-brief.sh --log ~/projects
# Review logs later
cat /tmp/daily-collab-brief.log
```

## Exit Codes

| Code | Meaning |
|------|---------|
| 0 | Success |
| 1 | Error (missing dependencies, invalid directory, etc.) |

## Supported File Types

The tool scans for TODOs in the following file types:
- Shell scripts (`.sh`)
- JavaScript/TypeScript (`.js`, `.ts`)
- Python (`.py`)
- Go (`.go`)
- Rust (`.rs`)
- Java (`.java`)
- Markdown (`.md`)

## Recognized TODO Patterns

The script detects:
- `TODO:` - Standard tasks
- `FIXME:` - Bugs to fix
- `XXX:` - Critical issues

## Important Files Detection

Automatically highlights these key files if present:
- `README.md`
- `Makefile`
- `package.json`
- `go.mod`
- `Cargo.toml`
- `pyproject.toml`
- `requirements.txt`
- `.github/workflows`
- `docker-compose.yml`
- `.env.example`

## Troubleshooting

### Git not found
```bash
# Install git
sudo apt-get install git  # Ubuntu/Debian
brew install git          # macOS
```

### Permission denied
```bash
# Make script executable
chmod +x daily-collab-brief.sh
```

### No output for a directory
This could mean:
- Directory doesn't exist
- Directory is not readable (permissions)
- No git repository (expected - tool handles this gracefully)
- No TODOs found (also OK - tool reports this)

### Slow on large repositories
- Use `--max-commits` to limit output
- Use `--max-todos` to limit TODO display
- Filter directories to the ones you need

## Performance Considerations

- Searches use `find` with exclusions for `.git`, `node_modules`, `.venv`
- Results are limited by `--max-commits` and `--max-todos` for performance
- Consider running on smaller subsets for very large monorepos

## Requirements

- **Bash 4.0+** - Most modern Unix systems
- **Git** - For repository analysis
- **Standard Unix tools** - grep, find, sed

## Security

- The tool only reads files, doesn't modify anything
- Config files are sourced (be careful with untrusted configs)
- Logs contain no sensitive information
- All file paths are displayed, no credentials are exposed

## License

MIT License - See LICENSE file for details

## Contributing

Found a bug or want a feature? Contributions welcome!

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## Author

**Clawdbot Build Agent**  
Built for Thomas & Herbert Collaboration

---

**Last Updated:** 2024-02-02  
**Version:** 1.0  
**Status:** Production Ready ✅
