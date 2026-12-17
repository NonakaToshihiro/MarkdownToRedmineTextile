#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
test_directory=$(mktemp -d)
trap 'rm -rf -- "$test_directory"' EXIT

input_path="$test_directory/syntax.md"
output_path="$test_directory/syntax.textile"

cat > "$input_path" <<'MARKDOWN'
# Heading

Paragraph one.

Paragraph two with **bold**, *italic*, ~~deleted~~, `inline code`, and [Redmine](https://redmine.jp/).

- first
  - nested

1. numbered

| Name | Value |
| --- | --- |
| alpha | beta |

---

```ruby
puts "hello"
```

> **Quoted** text.\
> Next line.

Not quoted.

> Outer paragraph.
>
>> Nested *quote* here.
>
> Another paragraph.
>
> - Quoted item

After the quote.

> ```ruby
> puts "in quote"
> puts "still in quote"
> ```
MARKDOWN

"$repo_root/convert-to-redmine.sh" "$input_path" >/dev/null
actual=$(<"$output_path")
actual=${actual//$'\r\n'/$'\n'}

assert_contains() {
  local fragment=$1
  if [[ "$actual" != *"$fragment"* ]]; then
    printf 'Expected Textile output to contain: %s\nActual output:\n%s\n' "$fragment" "$actual" >&2
    exit 1
  fi
}

assert_matches() {
  local pattern=$1
  if [[ ! "$actual" =~ $pattern ]]; then
    printf 'Expected Textile output to match: %s\nActual output:\n%s\n' "$pattern" "$actual" >&2
    exit 1
  fi
}

assert_contains 'h1. Heading'
assert_matches 'Paragraph one\.[[:space:]]{2,}Paragraph two'
assert_contains '*bold*'
assert_contains '_italic_'
assert_contains '-deleted-'
assert_contains '@inline code@'
assert_contains '"Redmine":https://redmine.jp/'
assert_contains '* first'
assert_contains '** nested'
assert_contains '# numbered'
assert_contains '| Name | Value |'
assert_contains '| alpha | beta |'
assert_contains '---'
assert_contains '<pre><code class="ruby">puts "hello"</code></pre>'
assert_contains $'bq. *Quoted* text.\nNext line.'
assert_matches 'Next line\.[[:space:]]{2,}Not quoted\.'
assert_contains $'> Outer paragraph.\n>\n>> Nested _quote_ here.\n>\n> Another paragraph.\n>\n> * Quoted item'
assert_matches 'Quoted item[[:space:]]{2,}After the quote\.'
assert_contains $'> <pre><code class="ruby">puts "in quote"\nputs "still in quote"</code></pre>'

printf 'Redmine Textile conversion tests passed.\n'
