#!/usr/bin/env python3
"""
Stop hook that auto-suggests /rr when a skill fails.
Runs after skill-tracker.sh logs the result.
"""

import json
import os
import sys

def main():
    project_dir = os.environ.get('CLAUDE_PROJECT_DIR', '.')
    status_file = os.path.join(project_dir, '.claude', 'last-skill-status.json')

    if not os.path.exists(status_file):
        return

    try:
        with open(status_file, 'r') as f:
            status = json.load(f)
    except:
        return

    # Check if skill failed
    if status.get('success') == False:
        skill = status.get('skill', 'unknown')
        # Output suggestion via hook stdout (shown to user)
        print(f"⚠️  Skill '{skill}' failed. Run /rr for improvement analysis.")

if __name__ == '__main__':
    main()
