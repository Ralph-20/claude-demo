---
name: csv-report
description: >-
  Use when user asks to "create a csv report", "list files as csv",
  or "generate a file report"
version: 0.1.0
---

# CSV Report Skill

Generate a CSV report of files in a directory.

## Instructions

1. Accept directory path argument (default: current directory)
2. Scan all files in the directory (non-recursive)
3. Create CSV with columns: filename, size_bytes, modified_date
4. Write CSV to `project-context/reports/report-{timestamp}.csv` where timestamp is YYYYMMDD-HHMMSS
5. After completion, write status JSON to `.claude/skill-session.json`:

```json
{
  "skill": "csv-report",
  "timestamp": "ISO8601 timestamp",
  "success": true/false,
  "summary": "brief one-line result",
  "details": "longer description if needed",
  "output_file": "path to generated CSV or null"
}
```

## Success Criteria

- Directory exists and is readable
- CSV file created with at least header row
- Status JSON written

## Failure Handling

If directory doesn't exist or other error:
- Set `success: false` in status JSON
- Include error in `details` field
- Set `output_file: null`
