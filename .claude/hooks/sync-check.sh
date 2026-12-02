#!/usr/bin/env bash
# UserPromptSubmit hook: on every message from the human it checks cheaply whether the teammate has
# pushed something, and whether they touched the same files as you. It stays silent when there is nothing to report.
# The fetch runs in the background (at most once per ~2 minutes), so the hook adds no delay;
# the comparison uses the result of the previous fetch.

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
git rev-parse --verify -q HEAD >/dev/null 2>&1 || exit 0

DEADLINE=1796511540   # Sat 2026-12-05 23:59 CET

gitdir=$(git rev-parse --git-dir 2>/dev/null)
if [ -z "$(find "$gitdir/FETCH_HEAD" -mmin -2 2>/dev/null)" ]; then
  ( GIT_TERMINAL_PROMPT=0 git fetch --quiet origin </dev/null >/dev/null 2>&1 & )
fi

git rev-parse --verify -q origin/main >/dev/null 2>&1 || exit 0

behind=$(git rev-list --count HEAD..origin/main 2>/dev/null || echo 0)
if [ "$behind" -gt 0 ]; then
  echo "[sync] В origin/main $behind новых коммит(ов), которых у тебя нет:"
  git log --format='  %h %an: %s' HEAD..origin/main 2>/dev/null | head -6
  theirs=$(git diff --name-only HEAD...origin/main 2>/dev/null)
  mine=$( { git diff --name-only HEAD 2>/dev/null; git ls-files --others --exclude-standard 2>/dev/null; git diff --name-only origin/main...HEAD 2>/dev/null; } | sort -u)
  if [ -n "$theirs" ] && [ -n "$mine" ]; then
    overlap=$(printf '%s\n' "$mine" | grep -Fx -f <(printf '%s\n' "$theirs") 2>/dev/null)
    if [ -n "$overlap" ]; then
      echo "[sync] КОНФЛИКТ ВЕРОЯТЕН — напарник менял те же файлы, что и ты:"
      printf '%s\n' "$overlap" | sed 's/^/  /'
      echo "  Закоммить своё, сделай git pull --rebase и разреши конфликт по правилам CLAUDE.md, раздел 2, до новых правок."
    else
      echo "[sync] Пересечений с твоими файлами нет. Сделай git pull --rebase перед следующей правкой."
    fi
  else
    echo "[sync] Сделай git pull --rebase перед следующей правкой."
  fi
fi

# Reminder about unpushed commits older than 45 minutes
oldest=$(git log --format=%ct --reverse origin/main..HEAD 2>/dev/null | head -1)
now=$(date +%s)
if [ -n "$oldest" ] && [ $((now - oldest)) -gt 2700 ]; then
  echo "[sync] Есть незапушенные коммиты старше 45 минут — напарник их не видит. pull --rebase && push."
fi

# Countdown in the last 3 hours before the deadline
left=$((DEADLINE - now))
if [ "$left" -gt 0 ] && [ "$left" -lt 10800 ]; then
  echo "[дедлайн] До сдачи осталось $((left / 3600))ч $(((left % 3600) / 60))м."
fi
exit 0
