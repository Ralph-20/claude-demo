#!/usr/bin/env python3
"""
PostToolUse hook for Skill matcher.
Captures skill invocation context from transcript for /rr analysis.
"""

import json
import sys
import os
from datetime import datetime

def parse_transcript(transcript_path):
    """Parse JSONL transcript to extract skill context."""
    messages = []
    skill_invoked = None
    user_request = None

    try:
        with open(transcript_path, 'r') as f:
            for line in f:
                if line.strip():
                    messages.append(json.loads(line))
    except Exception as e:
        return None, None, None, 0

    # Work backwards to find most recent skill and user request
    for msg in reversed(messages):
        msg_type = msg.get('type', '')

        # Find skill from system message with <command-name> tag
        if msg_type == 'system' and '<command-name>' in str(msg.get('message', {}).get('content', '')):
            content = msg.get('message', {}).get('content', '')
            # Extract skill name from <command-name>/skill-name</command-name>
            import re
            match = re.search(r'<command-name>/([^<]+)</command-name>', content)
            if match and not skill_invoked:
                skill_invoked = match.group(1)

        # Find most recent user message before skill invocation
        if msg_type == 'user' and not user_request:
            content = msg.get('message', {}).get('content', '')
            if isinstance(content, str):
                user_request = content[:500]  # Truncate long messages
            elif isinstance(content, list):
                # Handle array content format
                for item in content:
                    if isinstance(item, dict) and item.get('type') == 'text':
                        user_request = item.get('text', '')[:500]
                        break

        if skill_invoked and user_request:
            break

    return skill_invoked, user_request, transcript_path, len(messages)

def main():
    # Read hook input from stdin
    try:
        hook_input = json.load(sys.stdin)
    except:
        return

    transcript_path = hook_input.get('transcript_path')
    if not transcript_path:
        return

    # Parse transcript
    skill_invoked, user_request, _, message_count = parse_transcript(transcript_path)

    if not skill_invoked:
        return

    # Build context object
    context = {
        "skill_invoked": skill_invoked,
        "transcript_path": transcript_path,
        "user_request": user_request or "Unknown",
        "timestamp": datetime.now().isoformat(),
        "message_count": message_count
    }

    # Write to skill-context.json
    project_dir = os.environ.get('CLAUDE_PROJECT_DIR', '.')
    context_file = os.path.join(project_dir, '.claude', 'skill-context.json')

    os.makedirs(os.path.dirname(context_file), exist_ok=True)

    with open(context_file, 'w') as f:
        json.dump(context, f, indent=2)

if __name__ == '__main__':
    main()
