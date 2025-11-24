# Helper functions for managing git worktrees and branches
wt() {
  branch=$1
  if [[ -z "$branch" ]]; then
    echo "usage: wt <branch>"
    return 1
  fi

  repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "not in a git repo"; return 1; }
  repo=$(basename "$repo_root")
  safe_branch=${branch//\//-}
  dir="$HOME/Source/${repo}--${safe_branch}"

  git worktree add -b "$branch" "$dir"

  for item in ".claude" "CLAUDE.md"; do
    src="$repo_root/$item"
    dst="$dir/$item"

    if [[ -e "$src" ]]; then
      if [[ -e "$dst" || -L "$dst" ]]; then
        rm -rf "$dst"
      fi
      ln -s "$src" "$dst"
      echo "linked $item"
    fi
  done

  cd "$dir" || return
}
