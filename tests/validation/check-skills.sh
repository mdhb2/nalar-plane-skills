#!/usr/bin/env bash
# check-skills.sh — static validation for NPS SKILL.md files.
# PASS/FAIL per skills/np-*/SKILL.md; summary "PASS: N, FAIL: M"; exit 0 iff M == 0.
# Ignores everything except skills/np-*/SKILL.md (AGENTS.md/docs not checked).
set -u

pass=0
fail=0

shopt -s nullglob
skills=( skills/np-*/SKILL.md )
shopt -u nullglob

if [ "${#skills[@]}" -eq 0 ]; then
  echo "FAIL (no skills/np-*/SKILL.md found)"
  echo "PASS: 0, FAIL: 1"
  exit 1
fi

for f in "${skills[@]}"; do
  dir="$(basename "${f%/*}")"
  errors=""

  # (a) opening --- block
  if [ "$(head -n 1 "$f")" != "---" ]; then
    errors="${errors} missing-opening-frontmatter;"
  fi

  # (b) ^name: present and == folder name
  name="$(grep -m1 -E '^name:' "$f" | sed -E 's/^name:[[:space:]]*//')"
  if [ -z "${name:-}" ]; then
    errors="${errors} missing-name;"
  elif [ "$name" != "$dir" ]; then
    errors="${errors} name-mismatch($name!=$dir);"
  fi

  # (c) ^description: present and non-empty
  desc="$(grep -m1 -E '^description:' "$f" | sed -E 's/^description:[[:space:]]*//')"
  if [ -z "${desc:-}" ]; then
    errors="${errors} missing-description;"
  fi

  # (d) line count < 500
  lines="$(wc -l < "$f" | tr -d ' ')"
  if [ "$lines" -ge 500 ]; then
    errors="${errors} too-many-lines($lines);"
  fi

  # (e) secret pattern (case-insensitive)
  if grep -qiE 'api[_-]?token|secret|bearer|private[_-]?key|password[[:space:]]*=' "$f"; then
    errors="${errors} secret-pattern;"
  fi

  if [ -z "$errors" ]; then
    echo "PASS $dir"
    pass=$((pass + 1))
  else
    echo "FAIL $dir: $errors"
    fail=$((fail + 1))
  fi
done

echo "PASS: $pass, FAIL: $fail"
[ "$fail" -eq 0 ]
