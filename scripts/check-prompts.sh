#!/usr/bin/env bash
# Validates playbook structure:
#  1. Every *.prompt.md has the required sections.
#  2. Every relative markdown link resolves to an existing file.
#  3. YAML templates parse.
set -euo pipefail
cd "$(dirname "$0")/.."

fail=0
required=("## Role" "## Inputs" "## Rules" "## Steps" "## Outputs" "## Definition of Done" "## Handoff")

echo "==> Checking prompt sections"
while IFS= read -r f; do
  for h in "${required[@]}"; do
    if ! grep -qx "$h" "$f"; then
      echo "FAIL: $f missing section '$h'"
      fail=1
    fi
  done
done < <(find . -name '*.prompt.md' -not -path './node_modules/*' | sort)

echo "==> Checking relative links and YAML"
python3 - <<'PY' || fail=1
import pathlib, re, sys
root = pathlib.Path('.')
bad = 0
link = re.compile(r'\[[^\]]*\]\(([^)\s]+)\)')
for md in root.rglob('*.md'):
    if 'node_modules' in md.parts:
        continue
    in_fence = False
    for n, line in enumerate(md.read_text(encoding='utf-8').splitlines(), 1):
        if line.lstrip().startswith('```'):
            in_fence = not in_fence
            continue
        if in_fence:
            continue
        for target in link.findall(line):
            if re.match(r'^(https?:|mailto:|#|file:)', target) or '{{' in target:
                continue
            path = target.split('#', 1)[0]
            if path and not (md.parent / path).exists():
                print(f'FAIL: {md}:{n} broken link -> {target}')
                bad = 1
try:
    import yaml
    for y in root.rglob('*.yaml'):
        yaml.safe_load(y.read_text(encoding='utf-8'))
    for y in root.rglob('*.yml'):
        yaml.safe_load(y.read_text(encoding='utf-8'))
except ImportError:
    print('WARN: PyYAML not installed, skipping YAML validation')
except Exception as e:
    print(f'FAIL: YAML error: {e}')
    bad = 1
sys.exit(bad)
PY

if [[ $fail -ne 0 ]]; then
  echo "Playbook checks FAILED"
  exit 1
fi
echo "All playbook checks passed"
