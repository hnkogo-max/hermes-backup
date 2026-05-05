#!/bin/bash
# create_task.sh - Creates standardized task file for Mike Handoff system

set -e

# Configuration
AGENTS_DIR="${AGENTS_DIR:-$HOME/agents}"
OUTBOX="${AGENTS_DIR}/mike/outbox"

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --agent|-a)
            AGENT="$2"
            shift 2
            ;;
        --type|-t)
            TYPE="$2"
            shift 2
            ;;
        --params|-p)
            PARAMS="$2"
            shift 2
            ;;
        --priority)
            PRIORITY="$2"
            shift 2
            ;;
        --deadline)
            DEADLINE="$2"
            shift 2
            ;;
        --request)
            REQUEST="$2"
            shift 2
            ;;
        --user-id)
            USER_ID="$2"
            shift 2
            ;;
        --attachment)
            ATTACHMENTS+=("$2")
            shift 2
            ;;
        --memory)
            MEMORY_REFS+=("$2")
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 --agent finance-agent --type finance_report --params '{...}'"
            exit 1
            ;;
    esac
done

# Validate required fields
if [[ -z "$AGENT" ]] || [[ -z "$TYPE" ]]; then
    echo "Error: --agent and --type are required"
    echo "Usage: $0 --agent AGENT_NAME --type TASK_TYPE"
    exit 1
fi

# Set defaults
PRIORITY="${PRIORITY:-medium}"
REQUEST="${REQUEST:-Manual task creation}"
USER_ID="${USER_ID:-cli:user}"

# Generate IDs
TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
UUID=$(cat /proc/sys/kernel/random/uuid 2>/dev/null || head -c 16 /dev/urandom | xxd -p | head -c 8)
TASK_ID="task-${UUID}"

# Create filename
FILENAME="TO_${AGENT}_${TIMESTAMP}_${UUID}.json"
FILEPATH="${OUTBOX}/${FILENAME}"

# Ensure directory exists
mkdir -p "$OUTBOX"

# Build attachments JSON
ATTACHMENTS_JSON="[]"
if [[ ${#ATTACHMENTS[@]} -gt 0 ]]; then
    ATTACHMENTS_JSON=$(printf '%s\n' "${ATTACHMENTS[@]}" | jq -R . | jq -s .)
fi

# Build memory refs JSON
MEMORY_JSON="[]"
if [[ ${#MEMORY_REFS[@]} -gt 0 ]]; then
    MEMORY_JSON=$(printf '%s\n' "${MEMORY_REFS[@]}" | jq -R . | jq -s .)
fi

# Build params JSON (default empty object if not provided)
PARAMS_JSON="${PARAMS:-{}}"

# Generate deadline if not provided
if [[ -z "$DEADLINE" ]]; then
    # Default: 1 hour from now
    DEADLINE=$(date -d '+1 hour' -Iseconds 2>/dev/null || date -v+1H -Iseconds)
fi

# Create task file
cat > "$FILEPATH" << EOF
{
  "handoff": {
    "id": "${TASK_ID}",
    "from": "mike",
    "to": "${AGENT}",
    "timestamp_created": "$(date -Iseconds)",
    "priority": "${PRIORITY}",
    "deadline": "${DEADLINE}",
    "status": "pending"
  },
  "context": {
    "user_id": "${USER_ID}",
    "original_request": "${REQUEST}",
    "chat_source": "cli",
    "thread_id": null
  },
  "task": {
    "type": "${TYPE}",
    "params": ${PARAMS_JSON}
  },
  "memory_refs": ${MEMORY_JSON},
  "attachments": ${ATTACHMENTS_JSON},
  "history": []
}
EOF

echo "Task created: $FILENAME"
echo "  Agent: $AGENT"
echo "  Type: $TYPE"
echo "  Priority: $PRIORITY"
echo "  Deadline: $DEADLINE"
echo "  Path: $FILEPATH"

# Log the handoff
LOGFILE="${AGENTS_DIR}/mike/handoff.log"
mkdir -p "$(dirname "$LOGFILE")"
echo "[$(date -Iseconds)] CREATED $FILENAME for $AGENT (type: $TYPE, priority: $PRIORITY)" >> "$LOGFILE"

exit 0
