#!/usr/bin/env bash
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

if command -v gitleaks >/dev/null 2>&1; then
  gitleaks git --redact --no-banner .
  exit $?
fi

patterns=(
  'BEGIN (RSA |EC |DSA |OPENSSH |PGP )?PRIVATE KEY'
  'gh[pousr]_[A-Za-z0-9]{20,}'
  'AKIA[0-9A-Z]{16}'
  'AIza[0-9A-Za-z_-]{35}'
  'xox[baprs]-[A-Za-z0-9-]+'
)

found=0
while IFS= read -r file; do
  [[ -f "$file" ]] || continue
  for pattern in "${patterns[@]}"; do
    if grep -Iq . "$file" && grep -IEn "$pattern" "$file" >/dev/null; then
      grep -IEn "$pattern" "$file" >&2
      found=1
    fi
  done
done < <(git ls-files --cached --others --exclude-standard)

if [[ $found -ne 0 ]]; then
  echo "Secret patterns detected. Install gitleaks for full repository scanning." >&2
  exit 1
fi

echo "Fallback secret scan passed."
