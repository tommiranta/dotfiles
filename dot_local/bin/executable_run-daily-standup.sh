#!/usr/bin/env bash
# Saves the daily standup as a Slack draft reply. Pass --preview to print it instead.
# Runs headless, so every tool the skill needs is allowlisted. Slack is limited to
# reading and saving a draft, so this job cannot post.
set -euo pipefail

tools=(
  "Bash(gh search prs:*)" "Bash(gh auth status:*)" "Bash(gh api user:*)" "Read"
  "mcp__claude_ai_Slack__slack_read_channel"
  "mcp__claude_ai_Slack__slack_read_user_profile"
  "mcp__claude_ai_Slack__slack_send_message_draft"
  "mcp__claude_ai_Linear__list_issues"
  "mcp__claude_ai_Notion__notion-get-tool-access"
  "mcp__claude_ai_Notion__notion-get-users"
  "mcp__claude_ai_Notion__notion-search"
  "mcp__claude_ai_Notion__notion-ai-search"
  "mcp__claude_ai_Notion__notion-fetch"
  "mcp__claude_ai_Notion__notion-list-recent-pages"
  "mcp__claude_ai_Google_Calendar__list_events"
  "mcp__claude_ai_PagerDuty__browse_incidents"
)

# Skips days with a full-day Out of Office event in Google Calendar.
# Nobody is there to answer when this runs from launchd, so the skill's OK step is
# pre-approved: the draft lands in Slack Drafts & Sent and gets edited there.
unattended="Before running the skill, call list_events for today with eventType OUT_OF_OFFICE. If an out-of-office event covers 12:00 local time and lasts at least 4 hours, the user is off today: print 'Out of office today, no standup drafted.' and stop without calling any other tool. Shorter OOO blocks (school runs and similar) do not count. This run is unattended and nobody can answer questions. The user has pre-approved the draft: skip the OK step and save the Slack draft directly. List any open points in the final report instead of asking. Use the layout saved in ~/.claude/data-engineering-team/daily-standup.json."

cd "$HOME"
exec claude -p "/data-engineering-team:daily-standup $*" \
  --append-system-prompt "$unattended" \
  --allowedTools "$(IFS=,; echo "${tools[*]}")"
