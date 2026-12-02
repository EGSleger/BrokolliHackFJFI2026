#!/usr/bin/env bash
# SessionStart hook: at the start of every session (and after /clear or compaction) gives Claude
# a fresh picture: who it is, time to the deadline, new commits from the teammate, and their status.
# Its output goes into Claude's context. It must never fail the session, so errors are swallowed.

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
git rev-parse --git-dir >/dev/null 2>&1 || exit 0

KICKOFF=1796396400    # Fri 2026-12-04 16:00 CET
FREEZE=1796500800     # Sat 2026-12-05 21:00 CET
DEADLINE=1796511540   # Sat 2026-12-05 23:59 CET

echo "=== Синхронизация команды (хук SessionStart) ==="

# --- Identity ---------------------------------------------------------------
ROLE=""
if [ -f CLAUDE.local.md ]; then
  ROLE=$(sed -n 's/^role:[[:space:]]*\([ABab]\).*/\1/p' CLAUDE.local.md | head -1 | tr 'ab' 'AB')
  echo "--- CLAUDE.local.md (кто ты) ---"
  head -20 CLAUDE.local.md
else
  echo "ВНИМАНИЕ: нет CLAUDE.local.md — неизвестно, чей ты Claude (A или B)."
  echo "Ничего не меняй в репозитории, пока не выполнишь онбординг: CLAUDE.md, раздел 9 (или /onboard)."
fi

# --- Time -------------------------------------------------------------------
now=$(date +%s)
fmt() { m=$(( $1 / 60 )); echo "$(( m / 60 ))ч $(( m % 60 ))м"; }
if [ "$now" -lt "$KICKOFF" ]; then
  echo "Время: до старта хакатона $(fmt $((KICKOFF - now))). КОД РЕШЕНИЯ ПИСАТЬ НЕЛЬЗЯ — только подготовка окружения и инфраструктуры."
elif [ "$now" -lt "$FREEZE" ]; then
  echo "Время: до дедлайна $(fmt $((DEADLINE - now))) (feature freeze через $(fmt $((FREEZE - now))))."
elif [ "$now" -lt "$DEADLINE" ]; then
  echo "Время: FEATURE FREEZE. До дедлайна $(fmt $((DEADLINE - now))). Только багфиксы, README, воспроизводимость."
else
  echo "Время: дедлайн сдачи (сб 23:59) прошёл. В main не пушить без явного решения капитана."
fi

# --- Fetch with a soft time limit (macOS has no `timeout`) ------------------
GIT_TERMINAL_PROMPT=0 git fetch --quiet origin </dev/null >/dev/null 2>&1 &
pid=$!
i=0
while kill -0 "$pid" 2>/dev/null && [ "$i" -lt 24 ]; do sleep 0.25; i=$((i + 1)); done
if kill -0 "$pid" 2>/dev/null; then
  kill "$pid" 2>/dev/null
  echo "(git fetch не успел за 6 с — данные о origin могут быть устаревшими)"
fi

# --- Where are we relative to origin/main ----------------------------------
branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
if git rev-parse --verify -q origin/main >/dev/null 2>&1 && git rev-parse --verify -q HEAD >/dev/null 2>&1; then
  behind=$(git rev-list --count HEAD..origin/main 2>/dev/null || echo 0)
  ahead=$(git rev-list --count origin/main..HEAD 2>/dev/null || echo 0)
  echo "Ветка: $branch | отстаёшь от origin/main на $behind, не запушено $ahead коммит(ов)."
  [ "$behind" -gt 0 ] && echo "→ Перед любыми правками: git pull --rebase"
  echo "--- Последние коммиты origin/main ---"
  git log --format='%h %ad %an: %s' --date=format:'%a %H:%M' -n 10 origin/main 2>/dev/null
fi

dirty=$(git status --short 2>/dev/null | head -20)
if [ -n "$dirty" ]; then
  echo "--- Незакоммиченные изменения ---"
  echo "$dirty"
fi

# --- Plan and the teammate's status (latest version from origin) ------------
show() { # $1 = path; prefer the origin/main version: it has the teammate's latest push
  if git cat-file -e "origin/main:$1" 2>/dev/null; then
    echo "--- $1 (из origin/main) ---"; git show "origin/main:$1" | head -60
  elif [ -f "$1" ]; then
    echo "--- $1 ---"; head -60 "$1"
  fi
}
case "$ROLE" in
  A) show coord/B.md ;;
  B) show coord/A.md ;;
  *) show coord/A.md; show coord/B.md ;;
esac
show coord/PLAN.md

echo "=== Конец блока синхронизации. Правила — в CLAUDE.md ==="
exit 0
