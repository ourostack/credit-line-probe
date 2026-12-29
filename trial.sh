#!/usr/bin/env bash
set -u
export HOME=$RUNNER_TEMP/home; mkdir -p "$HOME"
git config --global user.name "Made Up"; git config --global user.email made-up@example.com; git config --global init.defaultBranch main
try() { # name, text appended to track.md (printf format)
  echo "=== $1"
  export DESK=$RUNNER_TEMP/desk-$1; git init -q "$DESK"; mkdir -p "$DESK/garden" "$DESK/_meta"
  printf -- '---\ntrack: garden\n---\n# Garden\n' > "$DESK/garden/track.md"; echo keep > "$DESK/_meta/README.md"
  git -C "$DESK" add -A; git -C "$DESK" commit -qm first
  node call.mjs task_create '{"track":"garden","slug":"job","title":"Plant beans","status":"done"}' | head -c 200; echo
  printf "$2" >> "$DESK/garden/track.md"; git -C "$DESK" add -A; git -C "$DESK" commit -qm "from an older editor"
  local card before head; card=$DESK/garden/track.md; before=$(sha256sum < "$card"); head=$(git -C "$DESK" rev-parse HEAD)
  echo "-- first archive"; node call.mjs task_archive '{"track":"garden","slug":"job"}'
  [[ $before == $(sha256sum < "$card") ]] && echo "track.md: same bytes" || echo "track.md: CHANGED"
  [[ $head == $(git -C "$DESK" rev-parse HEAD) ]] && echo "commits: none added" || echo "commits: ADDED"
  ls -d "$DESK"/garden/job "$DESK"/garden/_archive/job 2>/dev/null; git -C "$DESK" status --porcelain
  echo "-- save as UTF-8, commit, archive again"
  iconv -f latin1 -t utf-8 "$card" > "$card.new" && mv "$card.new" "$card"; git -C "$DESK" commit -qam "saved as UTF-8"
  node call.mjs task_archive '{"track":"garden","slug":"job"}' | head -c 500; echo
  ls -d "$DESK"/garden/job "$DESK"/garden/_archive/job 2>/dev/null; cat "$card"; git -C "$DESK" status --porcelain
}
try prose 'See [the job](job/task.md) caf\xe9\n'
try table '\n## Tasks\n\n| Task | State |\n|---|---|\n| [job](job/task.md) | done |\n\nA caf\xe9\n'
