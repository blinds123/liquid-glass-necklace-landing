#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════
# JERRY PARALLEL ORCHESTRATOR
# Hormozi-native dependency-based parallel workflow engine.
#
# Usage:
#   ./jerry-run.sh <product-name> <competition-url> <product-keywords>
#   ./jerry-run.sh --resume <product-name>
#   ./jerry-run.sh --dry-run <product-name>
#   ./jerry-run.sh --level 3 <product-name> <competition-url> <product-keywords>
#   ./jerry-run.sh --check-only <product-name>
#
# Reads jerry-manifest-parallel.json, executes dependency levels,
# spawns parallel subagents, enforces gates, persists state.
# ═══════════════════════════════════════════════════════════════════

set -uo pipefail

# ─── Paths ────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PARALLEL_MANIFEST="$TEMPLATE_DIR/contracts/jerry-manifest-parallel.json"
BRIEF_GENERATOR="$SCRIPT_DIR/jerry-brief-generator-parallel.py"

# ─── Colors ───────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# ─── Defaults ─────────────────────────────────────────────────
DRY_RUN=false
RESUME=false
CHECK_ONLY=false
START_LEVEL=""
PRODUCT_NAME=""
COMPETITION_URL=""
PRODUCT_KEYWORDS=""
LANDER_DIR=""
MAX_RETRIES=2
SUBAGENT_TIMEOUT_S=600  # 10 min per subagent

# ─── Parse Args ───────────────────────────────────────────────
usage() {
    echo "Usage:"
    echo "  $0 <product-name> <competition-url> <product-keywords>"
    echo "  $0 --resume <product-name>"
    echo "  $0 --dry-run <product-name>"
    echo "  $0 --level N <product-name> <competition-url> <product-keywords>"
    echo "  $0 --check-only <product-name>"
    exit 1
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run)    DRY_RUN=true; shift ;;
        --resume)     RESUME=true; shift ;;
        --check-only) CHECK_ONLY=true; shift ;;
        --level)      START_LEVEL="$2"; shift 2 ;;
        --timeout)    SUBAGENT_TIMEOUT_S="$2"; shift 2 ;;
        -h|--help)    usage ;;
        -*)           echo "Unknown flag: $1"; usage ;;
        *)
            if [[ -z "$PRODUCT_NAME" ]]; then
                PRODUCT_NAME="$1"
            elif [[ -z "$COMPETITION_URL" ]]; then
                COMPETITION_URL="$1"
            elif [[ -z "$PRODUCT_KEYWORDS" ]]; then
                PRODUCT_KEYWORDS="$1"
            fi
            shift
            ;;
    esac
done

if [[ -z "$PRODUCT_NAME" ]]; then
    echo "❌ Product name required"
    usage
fi

# Resolve lander directory
if [[ "$RESUME" == "true" ]]; then
    LANDER_DIR="$TEMPLATE_DIR"
else
    LANDER_DIR="$TEMPLATE_DIR"
fi

TASKS_FILE="$LANDER_DIR/.tasks.json"
LOG_DIR="$LANDER_DIR/.jerry-logs"
mkdir -p "$LOG_DIR"

# ─── Helpers ──────────────────────────────────────────────────

log() {
    local level="$1"; shift
    local msg="$*"
    local ts
    ts="$(date '+%H:%M:%S')"
    case "$level" in
        INFO)    echo -e "${BLUE}[${ts}]${NC} $msg" ;;
        OK)      echo -e "${GREEN}[${ts}] ✅${NC} $msg" ;;
        WARN)    echo -e "${YELLOW}[${ts}] ⚠️${NC} $msg" ;;
        ERROR)   echo -e "${RED}[${ts}] ❌${NC} $msg" ;;
        RUN)     echo -e "${CYAN}[${ts}] ⚡${NC} $msg" ;;
        LEVEL)   echo -e "\n${BOLD}${CYAN}═══════════════════════════════════════════════${NC}"
                 echo -e "${BOLD}${CYAN}  $msg${NC}"
                 echo -e "${BOLD}${CYAN}═══════════════════════════════════════════════${NC}\n" ;;
        *)       echo -e "[${ts}] $msg" ;;
    esac
    echo "[$ts] [$level] $msg" >> "$LOG_DIR/jerry-run.log"
}

# ─── Manifest Loading ─────────────────────────────────────────

load_manifest_levels() {
    python3 -c "
import json, sys
with open('$PARALLEL_MANIFEST') as f:
    m = json.load(f)
for level in m['dependency_levels']:
    actions = ','.join([a['id'] for a in level['actions']])
    max_par = level.get('max_parallel_subagents', len(level['actions']))
    est = level.get('estimated_duration_s', 60)
    print(f\"{level['id']}|{level['name']}|{actions}|{max_par}|{est}\")
"
}

get_action_details() {
    local action_id="$1"
    python3 -c "
import json, sys
with open('$PARALLEL_MANIFEST') as f:
    m = json.load(f)
for level in m['dependency_levels']:
    for a in level['actions']:
        if a['id'] == '$action_id':
            print(json.dumps(a))
            sys.exit(0)
sys.exit(1)
"
}

get_level_actions_json() {
    local level_id="$1"
    python3 -c "
import json
with open('$PARALLEL_MANIFEST') as f:
    m = json.load(f)
for level in m['dependency_levels']:
    if level['id'] == '$level_id':
        print(json.dumps(level['actions']))
        break
"
}

# ─── Tasks.json State Management ──────────────────────────────

init_tasks() {
    if [[ ! -f "$TASKS_FILE" ]] || [[ "$RESUME" != "true" ]]; then
        cat > "$TASKS_FILE" <<EOF
{
  "product_name": "$PRODUCT_NAME",
  "competition_url": "$COMPETITION_URL",
  "product_keywords": "$PRODUCT_KEYWORDS",
  "started_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "status": "in_progress",
  "deployed_url": "",
  "levels": {}
}
EOF
        log INFO "Initialized .tasks.json"
    else
        log INFO "Resuming from existing .tasks.json"
    fi
}

get_task_status() {
    local action_id="$1"
    python3 -c "
import json, sys
try:
    with open('$TASKS_FILE') as f:
        tasks = json.load(f)
    for lid, ldata in tasks.get('levels', {}).items():
        if '$action_id' in ldata.get('actions', {}):
            print(ldata['actions']['$action_id'].get('status', 'pending'))
            sys.exit(0)
except: pass
print('pending')
"
}

set_task_status() {
    local action_id="$1"
    local status="$2"
    local detail="${3:-}"
    local level_id="$4"
    
    python3 -c "
import json
try:
    with open('$TASKS_FILE') as f:
        tasks = json.load(f)
except:
    tasks = {'levels': {}}

if '$level_id' not in tasks.get('levels', {}):
    tasks['levels']['$level_id'] = {'actions': {}}

tasks['levels']['$level_id']['actions']['$action_id'] = {
    'status': '$status',
    'detail': '''$detail''',
    'timestamp': '$(date -u +%Y-%m-%dT%H:%M:%SZ)'
}

with open('$TASKS_FILE', 'w') as f:
    json.dump(tasks, f, indent=2)
"
}

set_deployed_url() {
    local url="$1"
    python3 -c "
import json
try:
    with open('$TASKS_FILE') as f:
        tasks = json.load(f)
except:
    tasks = {}
tasks['deployed_url'] = '$url'
with open('$TASKS_FILE', 'w') as f:
    json.dump(tasks, f, indent=2)
"
}

get_deployed_url() {
    python3 -c "
import json
try:
    with open('$TASKS_FILE') as f:
        tasks = json.load(f)
    print(tasks.get('deployed_url', ''))
except:
    print('')
"
}

get_level_status() {
    local level_id="$1"
    python3 -c "
import json
try:
    with open('$TASKS_FILE') as f:
        tasks = json.load(f)
    level = tasks.get('levels', {}).get('$level_id', {})
    actions = level.get('actions', {})
    if not actions:
        print('pending')
    elif all(a.get('status') == 'pass' for a in actions.values()):
        print('complete')
    elif any(a.get('status') == 'fail' for a in actions.values()):
        print('failed')
    else:
        print('in_progress')
except:
    print('pending')
"
}

# ─── Dependency Checking ──────────────────────────────────────

check_deps_satisfied() {
    local action_id="$1"
    python3 "$BRIEF_GENERATOR" "$LANDER_DIR" --check-deps 2>/dev/null | \
        grep "^.*|${action_id}|" | \
        grep -q "READY"
}

get_unresolved_deps() {
    local action_id="$1"
    python3 "$BRIEF_GENERATOR" "$LANDER_DIR" --check-deps 2>/dev/null | \
        grep "^.*|${action_id}|" | \
        sed 's/.*|WAITING: //'
}

# ─── Gate Checking ────────────────────────────────────────────

check_gate() {
    local action_id="$1"
    python3 "$BRIEF_GENERATOR" "$LANDER_DIR" --check-gate "$action_id" \
        --product-name "$PRODUCT_NAME" \
        --competition-url "$COMPETITION_URL" \
        --product-keywords "$PRODUCT_KEYWORDS" 2>/dev/null
}

# ─── Brief Generation ─────────────────────────────────────────

generate_brief() {
    local action_id="$1"
    python3 "$BRIEF_GENERATOR" "$LANDER_DIR" --action "$action_id" \
        --product-name "$PRODUCT_NAME" \
        --competition-url "$COMPETITION_URL" \
        --product-keywords "$PRODUCT_KEYWORDS" 2>/dev/null
}

# ─── Subagent Spawning ────────────────────────────────────────

spawn_subagent() {
    local action_id="$1"
    local brief_json="$2"
    local level_id="$3"
    local log_file="$LOG_DIR/${action_id}.log"
    
    # Extract the instructions from the brief
    local instructions
    instructions=$(echo "$brief_json" | python3 -c "
import json, sys
brief = json.load(sys.stdin)
print(brief.get('instructions', ''))
")
    
    # Determine model preference
    local model_hint
    model_hint=$(echo "$brief_json" | python3 -c "
import json, sys
brief = json.load(sys.stdin)
print(brief.get('subagent_model', 'minimax'))
")
    
    log RUN "Spawning [$action_id] (owner: $(echo "$brief_json" | python3 -c "import json,sys; print(json.load(sys.stdin).get('owner','?'))")) → $model_hint"
    
    if [[ "$DRY_RUN" == "true" ]]; then
        log INFO "[DRY-RUN] Would spawn: $action_id"
        echo "$brief_json" > "$LOG_DIR/brief-${action_id}.json"
        return 0
    fi
    
    # Save brief for debugging
    echo "$brief_json" > "$LOG_DIR/brief-${action_id}.json"
    
    # Spawn via openclaw agent CLI
    # Run in background, capture output
    (
        local exit_code=0
        openclaw agent \
            --json \
            --session-id "jerry-${PRODUCT_NAME}-${action_id}" \
            -m "$instructions" \
            > "$log_file" 2>&1 || exit_code=$?
        
        # Write exit code to a marker file
        echo "$exit_code" > "$LOG_DIR/${action_id}.exitcode"
        
        # Try to extract deployed_url if this was a deploy action
        if [[ "$action_id" == "netlify-deploy" ]]; then
            local url
            url=$(grep -oE 'https?://[a-zA-Z0-9._-]+\.netlify\.app[a-zA-Z0-9./?=&_-]*' "$log_file" | head -1 || true)
            if [[ -n "$url" ]]; then
                echo "$url" > "$LOG_DIR/deployed-url.txt"
            fi
        fi
    ) &
    
    # Store the PID
    echo $! > "$LOG_DIR/${action_id}.pid"
}

wait_for_subagent() {
    local action_id="$1"
    local timeout="${2:-$SUBAGENT_TIMEOUT_S}"
    local pid_file="$LOG_DIR/${action_id}.pid"
    local exit_file="$LOG_DIR/${action_id}.exitcode"
    
    if [[ ! -f "$pid_file" ]]; then
        echo "no_pid"
        return 1
    fi
    
    local pid
    pid=$(cat "$pid_file")
    
    local elapsed=0
    while kill -0 "$pid" 2>/dev/null; do
        if [[ $elapsed -ge $timeout ]]; then
            log ERROR "[$action_id] Timeout after ${timeout}s (PID: $pid)"
            kill "$pid" 2>/dev/null || true
            echo "timeout" > "$exit_file"
            return 1
        fi
        sleep 2
        elapsed=$((elapsed + 2))
    done
    
    # Wait for the background subshell to finish writing exit code
    sleep 1
    
    if [[ -f "$exit_file" ]]; then
        local code
        code=$(cat "$exit_file")
        if [[ "$code" == "0" ]]; then
            echo "success"
            return 0
        else
            echo "exit_$code"
            return 1
        fi
    fi
    
    echo "unknown"
    return 1
}

wait_for_all_in_level() {
    # Accept action IDs as positional args (bash 3.2 compatible — no namerefs)
    local all_done=false
    local elapsed=0

    while [[ "$all_done" == "false" ]]; do
        all_done=true
        for action_id in "$@"; do
            local pid_file="$LOG_DIR/${action_id}.pid"
            if [[ -f "$pid_file" ]]; then
                local pid
                pid=$(cat "$pid_file")
                if kill -0 "$pid" 2>/dev/null; then
                    all_done=false
                fi
            fi
        done
        
        if [[ "$all_done" == "false" ]]; then
            if [[ $elapsed -ge $SUBAGENT_TIMEOUT_S ]]; then
                log ERROR "Level timeout after ${SUBAGENT_TIMEOUT_S}s — killing remaining subagents"
                for action_id in "$@"; do
                    local pid_file="$LOG_DIR/${action_id}.pid"
                    if [[ -f "$pid_file" ]]; then
                        local pid
                        pid=$(cat "$pid_file")
                        kill "$pid" 2>/dev/null || true
                        echo "timeout" > "$LOG_DIR/${action_id}.exitcode"
                    fi
                done
                break
            fi
            sleep 3
            elapsed=$((elapsed + 3))

            # Progress update every 30s
            if (( elapsed % 30 == 0 )); then
                local running=0
                for action_id in "$@"; do
                    local pid_file="$LOG_DIR/${action_id}.pid"
                    if [[ -f "$pid_file" ]]; then
                        local pid
                        pid=$(cat "$pid_file")
                        if kill -0 "$pid" 2>/dev/null; then
                            running=$((running + 1))
                        fi
                    fi
                done
                log INFO "Level in progress: $running subagents still running (${elapsed}s elapsed)"
            fi
        fi
    done
}

# ─── Level Execution ──────────────────────────────────────────

execute_level() {
    local level_id="$1"
    local level_name="$2"
    local action_ids="$3"
    local max_parallel="$4"
    
    log LEVEL "LEVEL: $level_id — $level_name"
    
    # Check if level already complete
    local level_status
    level_status=$(get_level_status "$level_id")
    if [[ "$level_status" == "complete" ]]; then
        log OK "[$level_id] Already complete — skipping"
        return 0
    fi
    
    # Parse action IDs
    IFS=',' read -ra ACTIONS <<< "$action_ids"
    
    # Identify ready actions (deps satisfied)
    local ready_actions=()
    local waiting_actions=()
    
    for action_id in "${ACTIONS[@]}"; do
        local task_status
        task_status=$(get_task_status "$action_id")
        
        if [[ "$task_status" == "pass" ]]; then
            log OK "[$action_id] Already passed — skipping"
            continue
        fi
        
        if check_deps_satisfied "$action_id"; then
            ready_actions+=("$action_id")
        else
            local unresolved
            unresolved=$(get_unresolved_deps "$action_id")
            waiting_actions+=("$action_id")
            log WARN "[$action_id] Waiting on: $unresolved"
        fi
    done
    
    if [[ ${#ready_actions[@]} -eq 0 ]]; then
        if [[ ${#waiting_actions[@]} -gt 0 ]]; then
            log ERROR "[$level_id] No actions ready — dependencies unresolved"
            for action_id in "${waiting_actions[@]}"; do
                local unresolved
                unresolved=$(get_unresolved_deps "$action_id")
                log ERROR "  $action_id → needs: $unresolved"
                set_task_status "$action_id" "blocked" "Unresolved deps: $unresolved" "$level_id"
            done
            return 1
        else
            log OK "[$level_id] All actions already complete"
            return 0
        fi
    fi
    
    log INFO "[$level_id] Launching ${#ready_actions[@]} parallel subagents: ${ready_actions[*]}"
    
    # Generate briefs and spawn subagents
    for action_id in "${ready_actions[@]}"; do
        set_task_status "$action_id" "running" "" "$level_id"
        
        local brief_json
        brief_json=$(generate_brief "$action_id")
        
        if [[ -z "$brief_json" ]]; then
            log ERROR "[$action_id] Failed to generate brief"
            set_task_status "$action_id" "fail" "Brief generation failed" "$level_id"
            continue
        fi
        
        spawn_subagent "$action_id" "$brief_json" "$level_id"
        
        # Respect max parallel by throttling launches
        if [[ ${#ready_actions[@]} -gt $max_parallel ]]; then
            sleep 1
        fi
    done
    
    # Wait for all subagents in this level
    log INFO "[$level_id] Waiting for ${#ready_actions[@]} subagents to complete..."

    wait_for_all_in_level "${ready_actions[@]}"
    
    # Check results and gates
    local level_failed=false
    for action_id in "${ready_actions[@]}"; do
        local exit_file="$LOG_DIR/${action_id}.exitcode"
        local exit_code=""
        
        if [[ -f "$exit_file" ]]; then
            exit_code=$(cat "$exit_file")
        fi
        
        if [[ "$exit_code" == "0" ]] || [[ "$DRY_RUN" == "true" ]]; then
            # Subagent succeeded — check gate
            local gate_result
            gate_result=$(check_gate "$action_id")
            local gate_passed
            gate_passed=$(echo "$gate_result" | python3 -c "import json,sys; print(json.load(sys.stdin).get('passed', False))" 2>/dev/null || echo "false")
            
            if [[ "$gate_passed" == "True" ]]; then
                log OK "[$action_id] Gate PASSED"
                set_task_status "$action_id" "pass" "$gate_result" "$level_id"
            else
                log ERROR "[$action_id] Gate FAILED: $gate_result"
                set_task_status "$action_id" "fail" "Gate failed: $gate_result" "$level_id"
                level_failed=true
            fi
        else
            log ERROR "[$action_id] Subagent failed (exit: $exit_code)"
            
            # Retry logic
            local retry_count
            retry_count=$(get_task_status "$action_id" | grep -o "retry_[0-9]*" | sed 's/retry_//' || echo "0")
            retry_count=${retry_count:-0}
            
            if [[ $retry_count -lt $MAX_RETRIES ]]; then
                retry_count=$((retry_count + 1))
                log WARN "[$action_id] Retry $retry_count/$MAX_RETRIES"
                set_task_status "$action_id" "retry_${retry_count}" "Exit code: $exit_code" "$level_id"
                
                # Re-spawn
                local brief_json
                brief_json=$(generate_brief "$action_id")
                spawn_subagent "$action_id" "$brief_json" "$level_id"
                
                # Wait for retry
                local retry_result
                retry_result=$(wait_for_subagent "$action_id")
                
                if [[ "$retry_result" == "success" ]]; then
                    local gate_result
                    gate_result=$(check_gate "$action_id")
                    local gate_passed
                    gate_passed=$(echo "$gate_result" | python3 -c "import json,sys; print(json.load(sys.stdin).get('passed', False))" 2>/dev/null || echo "false")
                    
                    if [[ "$gate_passed" == "True" ]]; then
                        log OK "[$action_id] Retry $retry_count PASSED"
                        set_task_status "$action_id" "pass" "Passed on retry $retry_count" "$level_id"
                    else
                        log ERROR "[$action_id] Retry $retry_count gate FAILED"
                        set_task_status "$action_id" "NEEDS_CONTEXT" "Failed after $retry_count retries" "$level_id"
                        level_failed=true
                    fi
                else
                    log ERROR "[$action_id] Retry $retry_count failed ($retry_result)"
                    set_task_status "$action_id" "NEEDS_CONTEXT" "Failed after $retry_count retries: $retry_result" "$level_id"
                    level_failed=true
                fi
            else
                log ERROR "[$action_id] Max retries ($MAX_RETRIES) exceeded — NEEDS_CONTEXT"
                set_task_status "$action_id" "NEEDS_CONTEXT" "Max retries exceeded" "$level_id"
                level_failed=true
            fi
        fi
    done
    
    # Special handling for deploy — capture URL
    for action_id in "${ready_actions[@]}"; do
        if [[ "$action_id" == "netlify-deploy" ]]; then
            local url_file="$LOG_DIR/deployed-url.txt"
            if [[ -f "$url_file" ]]; then
                local deploy_url
                deploy_url=$(cat "$url_file")
                set_deployed_url "$deploy_url"
                log OK "Captured deployed URL: $deploy_url"
            fi
        fi
    done
    
    if [[ "$level_failed" == "true" ]]; then
        log ERROR "[$level_id] LEVEL FAILED — some actions did not pass"
        return 1
    else
        log OK "[$level_id] LEVEL COMPLETE"
        return 0
    fi
}

# ─── Check-Only Mode ──────────────────────────────────────────

run_check_only() {
    log LEVEL "CHECK-ONLY MODE"
    
    local manifest_levels
    manifest_levels=$(load_manifest_levels)
    
    while IFS='|' read -r level_id level_name actions max_par est; do
        log INFO "[$level_id] $level_name"
        
        IFS=',' read -ra ACTION_LIST <<< "$actions"
        for action_id in "${ACTION_LIST[@]}"; do
            local gate_result
            gate_result=$(check_gate "$action_id" 2>/dev/null || echo '{"passed":false,"detail":"check failed"}')
            local gate_passed
            gate_passed=$(echo "$gate_result" | python3 -c "import json,sys; print(json.load(sys.stdin).get('passed', False))" 2>/dev/null || echo "false")
            local gate_detail
            gate_detail=$(echo "$gate_result" | python3 -c "import json,sys; print(json.load(sys.stdin).get('detail', ''))" 2>/dev/null || echo "")
            
            if [[ "$gate_passed" == "True" ]]; then
                log OK "  $action_id — $gate_detail"
            else
                log WARN "  $action_id — $gate_detail"
            fi
        done
    done <<< "$manifest_levels"
    
    echo ""
    log INFO "Check-only complete. Run without --check-only to execute."
}

# ─── Dry-Run Mode ─────────────────────────────────────────────

run_dry_run() {
    log LEVEL "DRY-RUN MODE — No subagents will be spawned"
    
    local manifest_levels
    manifest_levels=$(load_manifest_levels)
    
    while IFS='|' read -r level_id level_name actions max_par est; do
        log INFO "[$level_id] $level_name (max_parallel: $max_par, est: ${est}s)"
        
        IFS=',' read -ra ACTION_LIST <<< "$actions"
        for action_id in "${ACTION_LIST[@]}"; do
            local deps_satisfied=true
            if ! check_deps_satisfied "$action_id"; then
                deps_satisfied=false
                local unresolved
                unresolved=$(get_unresolved_deps "$action_id")
            fi
            
            if [[ "$deps_satisfied" == "true" ]]; then
                log RUN "  Would spawn: $action_id"
                
                # Generate and show brief summary
                local brief_json
                brief_json=$(generate_brief "$action_id")
                local owner
                owner=$(echo "$brief_json" | python3 -c "import json,sys; print(json.load(sys.stdin).get('owner','?'))" 2>/dev/null || echo "?")
                local model
                model=$(echo "$brief_json" | python3 -c "import json,sys; print(json.load(sys.stdin).get('subagent_model','?'))" 2>/dev/null || echo "?")
                local output
                output=$(echo "$brief_json" | python3 -c "import json,sys; print(json.load(sys.stdin).get('output','?'))" 2>/dev/null || echo "?")
                
                log INFO "    owner=$owner model=$model → $output"
            else
                log WARN "  Would WAIT: $action_id (needs: $unresolved)"
            fi
        done
    done <<< "$manifest_levels"
    
    echo ""
    log INFO "Dry-run complete. Run without --dry-run to execute."
}

# ─── Main Entry Point ─────────────────────────────────────────

main() {
    echo -e "${BOLD}${CYAN}"
    echo "═══════════════════════════════════════════════════════════"
    echo "  JERRY PARALLEL ORCHESTRATOR"
    echo "  Hormozi-native dependency-based workflow"
    echo "═══════════════════════════════════════════════════════════"
    echo -e "${NC}"
    
    log INFO "Product: $PRODUCT_NAME"
    [[ -n "$COMPETITION_URL" ]] && log INFO "Competition: $COMPETITION_URL"
    [[ -n "$PRODUCT_KEYWORDS" ]] && log INFO "Keywords: $PRODUCT_KEYWORDS"
    [[ -n "$START_LEVEL" ]] && log INFO "Starting from level: $START_LEVEL"
    [[ "$DRY_RUN" == "true" ]] && log INFO "Mode: DRY-RUN"
    [[ "$RESUME" == "true" ]] && log INFO "Mode: RESUME"
    [[ "$CHECK_ONLY" == "true" ]] && log INFO "Mode: CHECK-ONLY"
    echo ""
    
    # Validate manifest exists
    if [[ ! -f "$PARALLEL_MANIFEST" ]]; then
        log ERROR "Parallel manifest not found: $PARALLEL_MANIFEST"
        exit 1
    fi
    
    if [[ ! -f "$BRIEF_GENERATOR" ]]; then
        log ERROR "Brief generator not found: $BRIEF_GENERATOR"
        exit 1
    fi
    
    # Check-only mode
    if [[ "$CHECK_ONLY" == "true" ]]; then
        run_check_only
        exit 0
    fi
    
    # Dry-run mode
    if [[ "$DRY_RUN" == "true" ]]; then
        run_dry_run
        exit 0
    fi
    
    # Initialize tasks state
    init_tasks
    
    # Load all levels
    local manifest_levels
    manifest_levels=$(load_manifest_levels)
    
    local overall_failed=false
    local skip_until_level="$START_LEVEL"
    local skipping=false
    
    if [[ -n "$skip_until_level" ]]; then
        skipping=true
    fi
    
    # Execute each level in order
    while IFS='|' read -r level_id level_name actions max_par est; do
        # Handle --level flag
        if [[ "$skipping" == "true" ]]; then
            if [[ "$level_id" == "$skip_until_level" ]]; then
                skipping=false
            else
                log INFO "Skipping $level_id (before start level $skip_until_level)"
                continue
            fi
        fi
        
        # Handle --resume: skip completed levels
        if [[ "$RESUME" == "true" ]]; then
            local level_status
            level_status=$(get_level_status "$level_id")
            if [[ "$level_status" == "complete" ]]; then
                log OK "[$level_id] Already complete (resume) — skipping"
                continue
            fi
        fi
        
        # Execute the level
        if ! execute_level "$level_id" "$level_name" "$actions" "$max_par"; then
            overall_failed=true
            log ERROR "Pipeline halted at $level_id"
            
            # Check failure policy for each failed action
            local level_actions
            level_actions=$(get_level_actions_json "$level_id")
            local failure_policy
            failure_policy=$(echo "$level_actions" | python3 -c "
import json, sys
actions = json.load(sys.stdin)
# Default policy: abort on gate failure
print('abort')
" 2>/dev/null || echo "abort")
            
            if [[ "$failure_policy" == "abort" ]]; then
                log ERROR "Failure policy: ABORT — stopping pipeline"
                break
            elif [[ "$failure_policy" == "skip" ]]; then
                log WARN "Failure policy: SKIP — continuing to next level"
                continue
            fi
        fi
        
    done <<< "$manifest_levels"
    
    # Final status
    echo ""
    if [[ "$overall_failed" == "true" ]]; then
        log ERROR "JERRY PIPELINE FAILED"
        python3 -c "
import json
try:
    with open('$TASKS_FILE') as f:
        tasks = json.load(f)
    tasks['status'] = 'failed'
    tasks['failed_at'] = '$(date -u +%Y-%m-%dT%H:%M:%SZ)'
    with open('$TASKS_FILE', 'w') as f:
        json.dump(tasks, f, indent=2)
except: pass
"
        log INFO "Resume with: $0 --resume $PRODUCT_NAME"
        exit 1
    else
        log OK "JERRY PIPELINE COMPLETE"
        python3 -c "
import json
try:
    with open('$TASKS_FILE') as f:
        tasks = json.load(f)
    tasks['status'] = 'complete'
    tasks['completed_at'] = '$(date -u +%Y-%m-%dT%H:%M:%SZ)'
    with open('$TASKS_FILE', 'w') as f:
        json.dump(tasks, f, indent=2)
except: pass
"
        
        local final_url
        final_url=$(get_deployed_url)
        if [[ -n "$final_url" ]]; then
            log OK "Deployed URL: $final_url"
        fi
        
        exit 0
    fi
}

main
