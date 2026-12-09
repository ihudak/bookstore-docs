#!/usr/bin/env bash
# Content checks for the Bookstore documentation portal.
#
#   scripts/check-content.sh [<path>...]
#
# With paths (files or directories under docs/), the stub check covers only
# those; every other check runs over the whole portal. Prints one
# "FAIL <check>: <detail>" line per failure and exits 1 on any failure.
# Never prints a secret value.

set -u
cd "$(dirname "$0")/.." || exit 2

CODE_REPO="${BOOKSTORE_REPO:-/home/ihudak/dev/demo/bookstore}"
fails=0
fail() { printf 'FAIL %s: %s\n' "$1" "$2"; fails=$((fails + 1)); }

# The interpreter mkdocs runs under, which carries PyYAML.
MKPY=$(head -1 "$(command -v mkdocs)" | sed 's/^#!//')

# 1. stub — a page still carries the scaffold's stub marker.
paths=("$@")
[ ${#paths[@]} -eq 0 ] && paths=(docs)
while IFS= read -r f; do
  fail stub "$f"
done < <(grep -rlF --include='*.md' '**What belongs here:**' "${paths[@]}" 2>/dev/null | sort)

# 2. forbidden — content the documentation must never carry.
while IFS= read -r hit; do
  fail forbidden "$hit"
done < <(
  grep -rnoiE --include='*.md' \
    'SecurityController|ConfigController|ConfigModel|/api/v1/config|dt\.(failure|slowdown|crash|work\.hard|simulate)|\bfault|failure rate|unhealthy|storefront|amd808|tac886|mcp\.json' docs/
  grep -rnoiw --include='*.md' 'configs' docs/
)

# 3. secret — no value of the code repository's k8s secret, raw or decoded, and no
#    password default from its application*.properties. Fails when the code repository
#    can't be read, so a missing clone never passes as clean.
if ! secret_yaml=$(git -C "$CODE_REPO" show origin/master:k8s/secret.yaml 2>/dev/null) || [ -z "$secret_yaml" ]; then
  fail secret "cannot read origin/master:k8s/secret.yaml in $CODE_REPO (set BOOKSTORE_REPO)"
else
  props=$(git -C "$CODE_REPO" ls-tree -r --name-only origin/master 2>/dev/null \
    | grep -E 'src/main/resources/application[^/]*\.properties$' \
    | while IFS= read -r f; do git -C "$CODE_REPO" show "origin/master:$f"; done)
  n=$(SECRET_YAML="$secret_yaml" PROPS="$props" "$MKPY" -c '
import os, re, base64, subprocess, yaml
values = []
for doc in yaml.safe_load_all(os.environ["SECRET_YAML"]):
    if not isinstance(doc, dict):
        continue
    for key in ("data", "stringData"):
        for v in (doc.get(key) or {}).values():
            v = str(v).strip()
            if len(v) < 8:
                continue
            values.append(v)
            if key == "data":
                try:
                    d = base64.b64decode(v, validate=True).decode("utf-8").strip()
                    if len(d) >= 8:
                        values.append(d)
                except Exception:
                    pass
for default in re.findall(r"\$\{[A-Z_]*(?:PASS|PWD|TOKEN|SECRET)[A-Z_]*:([^}]+)\}", os.environ["PROPS"]):
    if len(default.strip()) >= 8:
        values.append(default.strip())
if not values:
    raise SystemExit("no values to check")
found = sum(1 for v in set(values)
            if subprocess.run(["grep", "-rqF", "--include=*.md", "--", v, "docs/"]).returncode == 0)
print(found)
' 2>/dev/null)
  case "$n" in
    0) ;;
    ''|*[!0-9]*) fail secret "the secret check could not run" ;;
    *) fail secret "${n} secret value(s) found" ;;
  esac
fi

# 4. nav — the public nav equals the internal nav without its internal block.
nav_diff=$("$MKPY" -c '
import yaml
class L(yaml.SafeLoader): pass
L.add_multi_constructor("", lambda loader, suffix, node: None)
pub = yaml.load(open("mkdocs.yml"), Loader=L)["nav"]
internal = [e for e in yaml.load(open("mkdocs.internal.yml"), Loader=L)["nav"]
            if not (isinstance(e, dict) and "Internal documentation" in e)]
print("" if pub == internal else "public and internal navs differ outside the internal block")
')
[ -n "$nav_diff" ] && fail nav "$nav_diff"

# 5. build — both portals build strictly. No -q: it hides the warnings --strict counts, and the build then exits 0.
for cfg in mkdocs.yml mkdocs.internal.yml; do
  if ! out=$(NO_MKDOCS_2_WARNING=1 mkdocs build --strict -f "$cfg" 2>&1); then
    fail build "$cfg: $(printf '%s' "$out" | grep -E 'WARNING|ERROR' | head -3 | tr '\n' ' ')"
  fi
done

# 6. vale — no error-level alert.
if ! out=$(vale --no-global --minAlertLevel=error --output=line docs/ 2>&1); then
  while IFS= read -r line; do fail vale "$line"; done < <(printf '%s\n' "$out" | head -20)
fi

# 7. gate2 — no internal marker in the public build.
while IFS= read -r f; do
  fail gate2 "$f"
done < <(grep -rl 'docs-visibility: internal' site/ 2>/dev/null)

[ "$fails" -eq 0 ] && { echo "OK: all content checks passed"; exit 0; }
echo "$fails check failure(s)"
exit 1
