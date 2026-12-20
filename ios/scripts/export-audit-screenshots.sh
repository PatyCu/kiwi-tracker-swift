#!/bin/sh
# Exports the screenshot each failed accessibility audit attaches (ScreenAudit.swift) from the
# result bundle in $1 to the folder in $2, named after its test, and prints their paths. Run by
# `make test-a11y`.
results=$1
out=$2
rm -rf "$out"
failed=$(xcrun xcresulttool get test-results tests --path "$results" 2>/dev/null |
  jq -r '.. | objects | select(.nodeType == "Test Case" and .result == "Failed") | .nodeIdentifier')
[ -n "$failed" ] || exit 0
echo "$failed" | while IFS= read -r test; do
  dir="$out/.raw/$test"
  xcrun xcresulttool export attachments --path "$results" --test-id "$test" \
    --output-path "$dir" >/dev/null 2>&1 || continue
  jq -r '.[].attachments[] | select(.suggestedHumanReadableName | startswith("Audit failure"))
    | .exportedFileName' "$dir/manifest.json" 2>/dev/null | head -1 | while IFS= read -r file; do
    name=$(echo "$test" | tr -c 'A-Za-z0-9\n' '_')
    mv "$dir/$file" "$out/$name.png" && echo "  screenshot: $out/$name.png"
  done
done
rm -rf "$out/.raw"
