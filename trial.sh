#!/usr/bin/env bash
set -u
export TRIAL=$RUNNER_TEMP/trial REAL_GIT=$(command -v git) HOME=$RUNNER_TEMP/home
mkdir -p "$TRIAL/bin" "$HOME"; cp shim-git "$TRIAL/bin/git"; chmod +x "$TRIAL/bin/git"; echo none > "$TRIAL/mode"
git config --global user.name "Made Up"; git config --global user.email made-up@example.com; git config --global init.defaultBranch main
git init -q --bare "$TRIAL/origin.git"
export DESK=$TRIAL/desk; other=$TRIAL/other
git clone -q "$TRIAL/origin.git" "$other" 2>/dev/null
mkdir -p "$other/garden" "$other/_meta"
printf -- '---\ntrack: garden\n---\n# Garden\n' > "$other/garden/track.md"; echo one > "$other/z.txt"; echo keep > "$other/_meta/README.md"
git -C "$other" add -A; git -C "$other" commit -qm first; git -C "$other" push -q origin main
git clone -q "$TRIAL/origin.git" "$DESK"
export PATH=$TRIAL/bin:$PATH
sync() { timeout 400 node "$PLUGIN/mcp/scripts/session-sync.js" --root "$DESK" 2>&1; echo "(exit $?)"; }
settle() { for i in $(seq 60); do pgrep -f sync-push.js >/dev/null || return 0; sleep 2; done; echo "worker still running"; }
where() { echo "behind by $($REAL_GIT -C "$DESK" rev-list --count HEAD..origin/main), z.txt=$(cat "$DESK/z.txt"), changed files: $($REAL_GIT -C "$DESK" status --porcelain | tr '\n' ';')"; }
state() { find "$HOME" "$DESK/.git" -name '*.json' -exec grep -l '"checkout"' {} + 2>/dev/null | while read -r f; do node -e 'const s=JSON.parse(require("fs").readFileSync(process.argv[1]));console.log("recorded:",JSON.stringify(s.checkout))' "$f" 2>/dev/null; done; }

echo "== 1. someone's edit is in the way"
echo two > "$other/z.txt"; echo new > "$other/new.md"; $REAL_GIT -C "$other" add -A; $REAL_GIT -C "$other" commit -qm second; $REAL_GIT -C "$other" push -q
echo mine > "$DESK/z.txt"; sync; settle; state; where
echo "== 2. the edit is gone, and Desk is killed part way through catching up"
$REAL_GIT -C "$DESK" checkout -q -- z.txt; echo interrupt > "$TRIAL/mode"; sync; settle; echo "mode now: $(cat "$TRIAL/mode")"; cat "$TRIAL/slow.log"; ls "$DESK/.git" | grep -i desk; state; where
echo "== 3. history questions take 45 seconds"
echo slow > "$TRIAL/mode"; date +%T; sync; date +%T; state; where
echo "== 4. what the background worker does (up to 12 minutes)"
for i in $(seq 72); do [[ $($REAL_GIT -C "$DESK" rev-parse HEAD) == $($REAL_GIT -C "$DESK" rev-parse origin/main) ]] && break; sleep 10; pgrep -f sync-push.js >/dev/null || { echo "no worker running at $(date +%T)"; break; }; done
date +%T; settle; state; where; ls "$DESK/.git" | grep -i desk; cat "$TRIAL/slow.log"
echo none > "$TRIAL/mode"
echo "== 5. desk_doctor: healthy"
$REAL_GIT -C "$DESK" commit-graph write --reachable --split; node doctor.mjs
echo "== 6. desk_doctor: lock from 60 days ago, commit-graph 5 days old"
find "$DESK/.git/objects/info" -name '*graph*' -exec touch -d '5 days ago' {} +
: > "$DESK/.git/objects/maintenance.lock"; touch -d '60 days ago' "$DESK/.git/objects/maintenance.lock"; node doctor.mjs
echo "== 7. after doing what it says"
mv "$DESK/.git/objects/maintenance.lock" "$DESK/.git/objects/maintenance.lock.old"
echo three > "$other/z.txt"; $REAL_GIT -C "$other" commit -qam third; $REAL_GIT -C "$other" push -q; $REAL_GIT -C "$DESK" pull -q --ff-only
$REAL_GIT -C "$DESK" commit-graph write --reachable --split; node doctor.mjs
