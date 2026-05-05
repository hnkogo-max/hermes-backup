---
title: Mike Handoff - File-Based Agent Coordination
name: mike-handoff
description: File-based coordination system for multi-agent workflows. Agents communicate via task/report JSON files in shared directories, not direct chat or API calls.
trigger: ["mike", "handoff", "agent coordination", "file-based agents", "multi-agent system"]
---

# Mike Handoff - File-Based Agent Coordination

## Architecture Overview

Multi-agent system where agents don't chat directly or call APIs. They communicate via **task files** and **report files** in shared directories.

```
User → Mike → task-file → Target Agent Profile → report-file → Mike → User
```

Each agent has its own Hermes profile with isolated memory/skills, but shares Obsidian vault and handoff directories.

---

## Directory Structure

```
~/agents/                    # Root of agent system
├── mike/                    # Coordinator (main bot)
│   ├── inbox/              # Tasks from user (via Telegram/CLI)
│   ├── outbox/             # Task files TO other agents
│   │   ├── TO_finance_2026-05-05_14-30-22.json
│   │   ├── TO_content_2026-05-05_14-31-15.json
│   │   └── ...
│   ├── reports/            # Incoming reports FROM agents
│   │   ├── FROM_finance_2026-05-05_14-32-01.json
│   │   └── ...
│   ├── archive/            # Completed tasks (by date)
│   │   ├── 2026/
│   │   │   └── 05/
│   │   │       └── task-uuid-completed.json
│   │   └── ...
│   └── handoff.log         # Log of all handoffs
│
├── finance-agent/          # Finance specialist (separate bot)
│   ├── inbox/              # Watch for TO_finance_*.json files
│   ├── outbox/             # Report files FROM_finance_*.json
│   ├── workdir/            # Working files (private)
│   ├── memory/             # Local agent memory (isolated)
│   └── config.yaml         # Agent-specific settings
│
├── content-agent/          # Content specialist
│   ├── inbox/
│   ├── outbox/
│   └── ...
│
├── vpn-admin/              # VPN management agent
│   └── ...
│
└── shared/                 # Common resources
    ├── obsidian/           # Shared vault (all agents)
    ├── templates/          # Task/report templates
    └── archive/            # Global completed tasks
```

---

## File Formats

### Task File (Mike → Agent)

**Filename format:** `TO_{agent-name}_{YYYY-MM-DD_HH-MM-SS}_{short-uuid}.json`

```json
{
  "handoff": {
    "id": "task-uuid-12345",
    "from": "mike",
    "to": "finance-agent",
    "timestamp_created": "2026-05-05T14:30:22Z",
    "priority": "high|medium|low",
    "deadline": "2026-05-05T15:00:00Z",
    "status": "pending"
  },
  "context": {
    "user_id": "telegram:557732747",
    "original_request": "Отчёт по расходам за вчера",
    "chat_source": "telegram",
    "thread_id": null
  },
  "task": {
    "type": "finance_report",
    "params": {
      "date_range": ["2026-05-04", "2026-05-04"],
      "currency": "RUB",
      "format": "telegram_summary",
      "include_charts": false
    }
  },
  "memory_refs": [
    "user_finance_categories",
    "preferred_currency",
    "last_report_date"
  ],
  "attachments": [
    "/shared/obsidian/daily/2026-05-04.md",
    "/shared/obsidian/expenses/may-2026.md"
  ],
  "history": []
}
```

### Report File (Agent → Mike)

**Filename format:** `FROM_{agent-name}_{YYYY-MM-DD_HH-MM-SS}_{task-uuid}.json`

```json
{
  "handoff": {
    "id": "task-uuid-12345",
    "from": "finance-agent",
    "to": "mike",
    "timestamp_completed": "2026-05-05T14:32:01Z",
    "duration_seconds": 99,
    "status": "success|partial|fail|timeout",
    "attempts": 1
  },
  "result": {
    "text": "💰 Расходы 04.05.2026\n\nВсего: 1 580 ₽\n• VPN сервер: 890 ₽\n• Cloud storage: 450 ₽\n• API credits: 240 ₽\n\nНа 12% меньше, чем в среднем за неделю.",
    "data": {
      "total": 1580,
      "currency": "RUB",
      "categories": {
        "infrastructure": 890,
        "storage": 450,
        "api": 240
      },
      "change_pct": -12
    },
    "files": [
      "/shared/obsidian/reports/finance_2026-05-04.md",
      "/shared/archive/reports/finance_2026-05-04.csv"
    ]
  },
  "facts_for_next": {
    "user_asked_about_vpn": true,
    "unusual_spending_detected": false,
    "vpn_cost_optimization_possible": true
  },
  "next_suggested": [
    {
      "agent": "vpn-admin",
      "reason": "User may want to optimize VPN costs (current plan expensive)",
      "priority": "low",
      "estimated_time": "5 min"
    }
  ],
  "errors": [],
  "logs": [
    "14:30:25 - Reading Obsidian daily notes",
    "14:30:30 - Calculating totals",
    "14:32:01 - Report generated"
  ]
}
```

---

## Handoff Process

```
[User in Telegram/CLI]
         ↓
Mike receives request
         ↓
Mike analyzes → determines target agent
         ↓
Mike writes: ~/mike/outbox/TO_finance_2026-05-05_14-30-22.json
         ↓
[Cron or file watcher] → triggers target agent profile
         ↓
Finance-agent (different Hermes profile) reads inbox/
         ↓
Finance-agent processes task
         ↓
Finance-agent writes: ~/finance-agent/outbox/FROM_finance_2026-05-05_14-32-01.json
         ↓
[Cron or watcher] → notifies Mike
         ↓
Mike reads reports/FROM_finance_*.json
         ↓
Mike analyzes result → responds to user
         ↓
[Optional: Mike creates follow-up task based on facts_for_next]
```

---

## Hermes Profile Setup

### 1. Create Profiles

```bash
# Create profiles for each agent
hermes profile create mike
hermes profile create finance-agent
hermes profile create content-agent
hermes profile create vpn-admin

# List profiles
hermes profile list
```

### 2. Configure Mike (Coordinator)

```bash
hermes profile use mike
hermes skills install mike-handoff

# Set handoff directories
hermes config set mike_handoff.outbox ~/agents/mike/outbox
hermes config set mike_handoff.reports ~/agents/mike/reports
hermes config set mike_handoff.archive ~/agents/mike/archive
```

### 3. Configure Worker Agents

```bash
hermes profile use finance-agent

# Watch for incoming tasks
hermes config set mike_handoff.inbox ~/finance-agent/inbox
hermes config set mike_handoff.outbox ~/finance-agent/outbox
hermes config set mike_handoff.obsidian ~/shared/obsidian
```

### 4. Cron Jobs for File Watching

```bash
# Check for new tasks every minute
hermes cron create "* * * * *" \
  --prompt "Check ~/agents/finance-agent/inbox/ for new TO_finance_*.json files. If found, process them and write report to outbox/" \
  --name "finance-watcher"

# Same for other agents
hermes cron create "* * * * *" \
  --prompt "Check ~/agents/mike/reports/ for new FROM_* files. If found, read and summarize for user." \
  --name "mike-report-collector"
```

---

## Agent Configuration

### Template: Agent SKILL.md

Each agent should have a skill defining:

```yaml
---
name: finance-agent
description: "Handles financial reports, expense tracking, budget analysis"
handoff:
  accepts_from: [mike]
  task_types:
    - finance_report
    - expense_categorization
    - budget_forecast
  trigger_keywords:
    - "расходы"
    - "отчёт по финансам"
    - "budget"
  output_format: json_report
  max_duration: 300  # seconds
  retry_on_fail: true
  retry_count: 1
tools:
  - terminal
  - file
  - execute_code
memory_keys:
  - user_finance_categories
  - preferred_currency
  - monthly_budget_limit
---

# Finance Agent

## Task Processing

1. Read task file from inbox/
2. Load referenced memory keys
3. Execute required analysis
4. Write report file to outbox/
5. Move processed task to workdir/completed/

## Error Handling

- If fail: status="fail", errors=["description"]
- If partial: status="partial", result includes what succeeded
- Always include logs for debugging
```

---

## Telegram Setup

### Option A: Separate Bots (Recommended)

Each agent = separate Telegram bot for clear separation.

```
Mike:        @your_mike_bot        → Main user interface
Finance:     @your_finance_bot     → Internal (rarely contacted directly)
Content:     @your_content_bot     → Internal
VPN-Admin:   @your_vpn_bot         → Internal
```

**Pros:** Clear isolation, easy to monitor, tokens separate  
**Cons:** More bot tokens to manage

### Option B: Single Bot + Topics (Groups)

One bot, different chats for each agent function.

```
User DM:     Personal coordination
Group 1:     Finance Agent logs
Group 2:     Content Agent logs
Group 3:     System notifications
```

**Pros:** One token, simpler  
**Cons:** Less isolation, harder to trace

---

## Creating New Task (Script)

```bash
#!/bin/bash
# create_task.sh - Creates standardized task file

AGENT=$1          # finance-agent, content-agent, etc.
TYPE=$2           # task type
PARAMS=$3         # JSON params
PRIORITY=${4:-medium}

TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
UUID=$(uuidgen | cut -d'-' -f1)
TASK_ID="task-${UUID}"

FILENAME="TO_${AGENT}_${TIMESTAMP}_${UUID}.json"

cat > ~/agents/mike/outbox/$FILENAME << EOF
{
  "handoff": {
    "id": "${TASK_ID}",
    "from": "mike",
    "to": "${AGENT}",
    "timestamp_created": "$(date -Iseconds)",
    "priority": "${PRIORITY}",
    "status": "pending"
  },
  "context": {
    "user_id": "${USER_ID}",
    "original_request": "${REQUEST}"
  },
  "task": {
    "type": "${TYPE}",
    "params": ${PARAMS}
  },
  "memory_refs": [],
  "attachments": []
}
EOF

echo "Task created: $FILENAME"
```

---

## Processing Report (Script)

```bash
#!/bin/bash
# process_reports.sh - Mike reads incoming reports

for report in ~/agents/mike/reports/FROM_*.json; do
    if [ -f "$report" ]; then
        echo "Processing: $report"
        
        # Extract key info
        FROM_AGENT=$(jq -r '.handoff.from' "$report")
        STATUS=$(jq -r '.handoff.status' "$report")
        TEXT=$(jq -r '.result.text' "$report")
        
        # Send to user
        echo "Agent ${FROM_AGENT} completed task: ${TEXT}"
        
        # Check for follow-up suggestions
        SUGGESTED=$(jq '.next_suggested | length' "$report")
        if [ "$SUGGESTED" -gt 0 ]; then
            echo "Follow-up suggested: $(jq -r '.next_suggested[0].agent' \"$report\")"
        fi
        
        # Archive
        mv "$report" ~/agents/mike/archive/completed/
    fi
done
```

---

## Memory Management

### Isolated Memory (Per Profile)

Each agent has its own memory in `~/.hermes/profiles/{agent}/memory/`:
- `user` - User preferences (unique per agent perspective)
- `memory` - Agent's operational knowledge

### Shared Memory (Obsidian)

All agents share `~/shared/obsidian/`:
```
obsidian/
├── daily/              # Daily notes (all agents write)
├── reports/            # Generated reports
├── projects/           # Project documentation
├── agents/
│   ├── mike/          # Mike's coordination notes
│   ├── finance/       # Finance knowledge base
│   └── content/       # Content guidelines
└── templates/         # Shared templates
```

---

## Error Handling & Retries

### Task Timeout

If agent doesn't complete in `max_duration`:
1. Status changes to `timeout`
2. Mike notified
3. Mike decides: retry, escalate to user, or reassign

### Failed Task

```json
{
  "handoff": {
    "status": "fail",
    "attempts": 2
  },
  "result": {
    "text": "Unable to generate report - missing data source",
    "data": {}
  },
  "errors": [
    "2026-05-05T14:35:00 - Could not connect to expense API",
    "2026-05-05T14:35:30 - Fallback to Obsidian failed, file not found"
  ],
  "next_suggested": [
    {
      "agent": "mike",
      "action": "escalate_to_user",
      "reason": "Critical data source unavailable"
    }
  ]
}
```

---

## Best Practices

1. **Keep tasks atomic** - One clear objective per task file
2. **Always include context** - Agent may not have chat history
3. **Use memory_refs** - Don't duplicate data in task file
4. **Log everything** - Include logs array for debugging
5. **Suggest next steps** - facts_for_next helps Mike chain tasks
6. **Clean up** - Move processed files to archive/ daily
7. **Version your schemas** - Add "version": "1.0" to JSON files

---

## Example: Complete Flow

```
User to Mike: "Какие у меня расходы были вчера?"

Mike:
1. Creates: TO_finance_2026-05-05_14-30-22_abc12.json
2. Waits (or cron triggers finance-agent)

Finance-agent:
1. Reads task from inbox/
2. Loads memory: user_finance_categories
3. Queries sources (Obsidian, APIs)
4. Generates report
5. Writes: FROM_finance_2026-05-05_14-32-01_abc12.json

Mike:
1. Discovers report in reports/
2. Reads JSON, extracts result.text
3. Sends to user: "💰 Расходы 04.05..."
4. Sees facts_for_next.vpn_cost_optimization_possible = true
5. (Optional) Asks user: "Вижу VPN дорогой. Хотите оптимизировать?"
6. If yes → Creates TO_vpn-admin_...json
```

---

## Quick Start Checklist

- [ ] Create Hermes profiles for each agent
- [ ] Set up directory structure (mkdir -p commands)
- [ ] Create symlink or bind mount for shared/obsidian
- [ ] Write agent-specific SKILL.md files
- [ ] Set up cron jobs for file watching
- [ ] Test: Manual task file → Agent processes → Report appears
- [ ] Test: Mike detects report → Responds appropriately
- [ ] Configure Telegram bots (or other platforms)
- [ ] Document agent capabilities for Mike's routing
