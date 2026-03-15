#!/usr/bin/env bash
# jerry-dag.sh - Visualize Jerry's Hormozi-native workflow
# Shows: Phase → Atomic Actions → Output artifacts

set -euo pipefail

MANIFEST="${1:-.}/contracts/jerry-manifest.json"
shift || true

if [[ ! -f "$MANIFEST" ]]; then
    echo "❌ Manifest not found: $MANIFEST"
    exit 1
fi

python3 -c "
import json

m = json.load(open('$MANIFEST'))

print('═' * 70)
print('  JERRY WORKFLOW DAG - Hormozi-Native')
print('  Process Map → Atomic Actions → One Output Per Brief')
print('═' * 70)
print()

total_actions = 0

for phase in m['phases']:
    phase_id = phase['id']
    phase_name = phase['name']
    owner = phase['owner']
    actions = phase.get('atomic_actions', [])
    
    print(f'┌─ PHASE: {phase_id.upper()} — {phase_name}')
    print(f'│  Owner: {owner}')
    print(f'│')
    
    for a in actions:
        total_actions += 1
        aid = a['id']
        aname = a['name']
        output = a['output']
        
        # Truncate output if too long
        if len(output) > 40:
            output = output[:37] + '...'
        
        print(f'│  ⚡ {aid}')
        print(f'│     → {output}')
    
    print(f'│')
    print(f'└─ ({len(actions)} action(s))')
    print()

print('═' * 70)
print(f'  TOTAL: {len(m[\"phases\"])} phases → {total_actions} atomic actions')
print(f'  Each action: ONE brief, ONE output, ONE gate')
print('═' * 70)

# Summary by owner
print()
print('Owner Summary:')
owners = {}
for phase in m['phases']:
    owner = phase['owner']
    owners[owner] = owners.get(owner, 0) + len(phase.get('atomic_actions', []))

for owner, count in sorted(owners.items(), key=lambda x: -x[1]):
    print(f'  {owner}: {count} atomic action(s)')
"
