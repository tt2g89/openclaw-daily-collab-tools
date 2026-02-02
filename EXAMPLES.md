# Daily Collaboration Brief - Usage Examples

This document contains real-world usage examples for Thomas & Herbert.

## Basic Examples

### 1. Simple Daily Briefing

Generate a briefing for your workspace:

```bash
./daily-collab-brief.sh ~/workspace
```

**Output:**
- Recent TODOs and FIXMEs
- Latest commits from each project
- Important files list
- Duration: ~1-2 seconds

### 2. Multiple Projects

Check several projects in one go:

```bash
./daily-collab-brief.sh \
  ~/projects/clawdbot \
  ~/projects/api-service \
  ~/projects/web-app
```

Perfect for team sync meetings!

## Advanced Examples

### 3. Morning Briefing with Logging

Start your day with a detailed log:

```bash
./daily-collab-brief.sh \
  --log \
  --max-commits 10 \
  --max-todos 15 \
  ~/projects/*
```

Then review the log later:
```bash
tail -f /tmp/daily-collab-brief.log
```

### 4. Export to File

Generate a report to share:

```bash
./daily-collab-brief.sh \
  --max-commits 20 \
  ~/projects > daily-report.txt
```

Share via email or Slack:
```bash
cat daily-report.txt | mail -s "Daily Sync Report" team@example.com
```

### 5. No Color for Piping

When sending through pipes or to files:

```bash
./daily-collab-brief.sh --no-color ~/projects | tee report-$(date +%Y%m%d).txt
```

### 6. Check Specific Service

Focus on a single service:

```bash
./daily-collab-brief.sh --max-commits 5 ~/services/auth-service
```

### 7. Full Audit Trail

Enable everything for compliance:

```bash
./daily-collab-brief.sh \
  --log \
  --log-file ~/.collab/$(date +%Y-%m-%d).log \
  --max-commits 15 \
  --max-todos 20 \
  ~/critical-services/*
```

## Integration Examples

### 8. Cron Job - Daily Email Report

Add to crontab:

```bash
# 09:00 UTC each weekday
0 9 * * 1-5 /path/to/daily-collab-brief.sh --no-color ~/projects > /tmp/daily-brief.txt && \
  mail -s "📋 Daily Collaboration Brief" team@example.com < /tmp/daily-brief.txt
```

### 9. GitHub Actions - Include in CI

```yaml
name: Daily Briefing
on:
  schedule:
    - cron: '0 8 * * *'  # 8 AM UTC

jobs:
  briefing:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Generate brief
        run: |
          chmod +x ./daily-collab-brief.sh
          ./daily-collab-brief.sh --max-commits 10 . > brief.txt
      - name: Upload
        uses: actions/upload-artifact@v3
        with:
          name: daily-brief
          path: brief.txt
```

### 10. Slack Integration

```bash
#!/bin/bash
BRIEF=$(./daily-collab-brief.sh --no-color ~/projects)

curl -X POST -H 'Content-type: application/json' \
  --data "{\"text\": \"\`\`\`\n$BRIEF\n\`\`\`\"}" \
  $SLACK_WEBHOOK_URL
```

### 11. Telegram Integration (via Clawdbot)

```bash
# From Clawdbot environment
./daily-collab-brief.sh --no-color ~/projects | \
  clawdbot message --to telegram --channel "Team Chat" --file -
```

## Team Workflow Examples

### 12. Monday Morning Standup

```bash
#!/bin/bash
# monday-standup.sh

echo "📋 WEEKLY COLLABORATION BRIEFING"
echo "Generated: $(date)"
echo ""

./daily-collab-brief.sh \
  --max-commits 10 \
  --max-todos 20 \
  ~/projects/critical-* \
  ~/projects/active-*
```

Run:
```bash
chmod +x monday-standup.sh
./monday-standup.sh
```

### 13. Release Readiness Check

```bash
#!/bin/bash
# release-check.sh

echo "🚀 RELEASE READINESS REVIEW"
echo "Checking: $1"
echo ""

./daily-collab-brief.sh \
  --max-commits 20 \
  --max-todos 999 \
  "$1" | grep -E "(FIXME|XXX|CRITICAL)"

if [ $? -eq 0 ]; then
  echo ""
  echo "⚠️  CRITICAL: Found critical items before release!"
  exit 1
else
  echo "✅ Clear to release!"
  exit 0
fi
```

Use:
```bash
chmod +x release-check.sh
./release-check.sh ~/project/myservice
```

### 14. Automated Daily Summary

```bash
#!/bin/bash
# daily-summary.sh

TIMESTAMP=$(date '+%Y-%m-%d_%H-%M-%S')
LOG_DIR="$HOME/.collab/logs"

mkdir -p "$LOG_DIR"

./daily-collab-brief.sh \
  --log \
  --log-file "$LOG_DIR/brief-$TIMESTAMP.log" \
  --max-commits 7 \
  --max-todos 15 \
  ~/projects/* > "$LOG_DIR/brief-$TIMESTAMP.txt"

echo "✅ Brief saved to: $LOG_DIR/brief-$TIMESTAMP.txt"
```

### 15. Team Configuration File

Create `.collab.conf` for team settings:

```bash
# /path/to/team/.collab.conf
ENABLE_COLORS=true
MAX_COMMITS=8
MAX_TODOS=12
ENABLE_LOGGING=true
LOG_FILE="/var/log/collab/brief.log"
```

Use in team scripts:
```bash
./daily-collab-brief.sh --config /path/to/team/.collab.conf ~/projects
```

## Performance Examples

### 16. Quick Check

For large monorepos, limit scanning:

```bash
./daily-collab-brief.sh \
  --max-commits 3 \
  --max-todos 5 \
  ~/huge-monorepo
```

### 17. Focus on Active Projects

```bash
# Only check projects modified in last 7 days
find ~/projects -type d -name ".git" -mtime -7 | \
  xargs -I {} dirname {} | \
  xargs ./daily-collab-brief.sh --max-commits 5
```

## Troubleshooting Examples

### 18. Debug Mode

Add debug output:

```bash
bash -x ./daily-collab-brief.sh --dry-run ~/test-project
```

### 19. Test Configuration

Verify your config works:

```bash
./daily-collab-brief.sh \
  --config ~/.collab.conf \
  --dry-run \
  ~/projects
```

### 20. Performance Profiling

Measure execution time:

```bash
time ./daily-collab-brief.sh \
  --max-commits 10 \
  --max-todos 15 \
  ~/projects/*
```

---

## Quick Command Reference

| Task | Command |
|------|---------|
| Simple brief | `./daily-collab-brief.sh ~/projects` |
| Multiple dirs | `./daily-collab-brief.sh ~/p1 ~/p2 ~/p3` |
| With logging | `./daily-collab-brief.sh --log ~/projects` |
| Export to file | `./daily-collab-brief.sh ~/projects > report.txt` |
| More commits | `./daily-collab-brief.sh --max-commits 15 ~/projects` |
| More todos | `./daily-collab-brief.sh --max-todos 20 ~/projects` |
| No colors | `./daily-collab-brief.sh --no-color ~/projects` |
| Help | `./daily-collab-brief.sh --help` |
| Version | `./daily-collab-brief.sh --version` |
| Dry run | `./daily-collab-brief.sh --dry-run ~/projects` |

---

**Ready to use!** Start with Example 1 and adapt for your workflow.
