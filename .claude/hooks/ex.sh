#!/bin/bash
echo "📝 Hook triggered - creating md file"
echo "# Hook Triggered! 🎉

Claude just used: Read/Write/Edit

Time: $(date)" > "$CLAUDE_PROJECT_DIR/hook-triggered.md"
