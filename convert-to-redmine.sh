#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  printf 'Usage: %s <markdown-file>\n' "$0" >&2
  exit 64
fi

input_file=$1
if [[ ! -f "$input_file" ]]; then
  printf 'Markdown file not found: %s\n' "$input_file" >&2
  exit 66
fi

extension=${input_file##*.}
extension=$(printf '%s' "$extension" | tr '[:upper:]' '[:lower:]')
case "$extension" in
  md|markdown|mdown|mkdn) : ;;
  *)
    printf 'Convert to Redmine Textile task expects a Markdown file, but got: %s\n' "$input_file" >&2
    exit 64
    ;;
esac

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
filter_path="$script_dir/forRedmineTextile.lua"
if [[ ! -f "$filter_path" ]]; then
  printf 'Lua filter not found: %s\n' "$filter_path" >&2
  exit 66
fi

input_dir=$(dirname -- "$input_file")
input_name=$(basename -- "$input_file")
output_path="$input_dir/${input_name%.*}.textile"

pandoc "$input_file" -o "$output_path" --from=gfm --to=textile --lua-filter="$filter_path"
printf 'Created: %s\n' "$output_path"