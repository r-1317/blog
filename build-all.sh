#!/bin/bash
set -eu

# 除外するファイル名をディレクトリ名なしで指定します。
excluded_filenames=(
  'README.md'
)

cd -- "$(dirname -- "$0")"

exclusion_args=()
for filename in "${excluded_filenames[@]}"; do
  # find -name がパターンとして解釈する文字をエスケープします。
  pattern=${filename//\\/\\\\}
  pattern=${pattern//\*/\\*}
  pattern=${pattern//\?/\\?}
  pattern=${pattern//\[/\\[}
  exclusion_args+=(! -name "$pattern")
done

find . -name .git -prune -o -type f \( -name '*.md' -o -name '*.markdown' -o -name '*.MD' \) \
  "${exclusion_args[@]}" \
  -exec bash -c '
    status=0
    for source_file do
      ./build.sh "$source_file" || status=1
    done
    exit "$status"
  ' bash {} +
