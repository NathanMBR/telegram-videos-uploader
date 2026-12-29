#!/usr/bin/env bash

set -euo pipefail

INPUT_JSON=""

ADD_TIMESTAMP=false
APPEND=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    -d)
      ADD_TIMESTAMP=true
      shift
      ;;
    -a|--append)
      APPEND=true
      shift
      ;;
    -*)
      echo "Error: Unknown option: $1"
      exit 1
      ;;
    *)
      if [[ -n "$INPUT_JSON" ]]; then
        echo "Error: Multiple input files provided"
        exit 1
      fi
      INPUT_JSON="$1"
      shift
      ;;
  esac
done

if [[ "$ADD_TIMESTAMP" == true && "$APPEND" == true ]]; then
  echo "Error: The -a/--append flag cannot be used together with the -d flag"
  exit 1
fi

if [[ -z "$INPUT_JSON" ]]; then
  echo "Error: Missing original json file"
  exit 1
fi

if [[ "${INPUT_JSON##*.}" != "json" ]]; then
  echo "Error: Path is not a .json file"
  exit 1
fi

if [[ ! -r "$INPUT_JSON" ]]; then
  echo "Error: File doesn't exist or cannot be read"
  exit 1
fi

if [[ "$ADD_TIMESTAMP" == true ]]; then
  TIMESTAMP="$(date +%s%3N 2>/dev/null || printf '%s000' "$(date +%s)")"
  OUTPUT_JSON="$(dirname "$INPUT_JSON")/videos_${TIMESTAMP}.json"
else
  OUTPUT_JSON="$(dirname "$INPUT_JSON")/videos.json"
fi

if [[ "$INPUT_JSON" -ef "$OUTPUT_JSON" ]]; then
  echo "Error: Input file cannot be the output file \"$OUTPUT_JSON\""
  exit 1
fi

APPEND_TO_EXISTING=false

if [[ "$APPEND" == true && -e "$OUTPUT_JSON" ]]; then
  if [[ ! -f "$OUTPUT_JSON" || ! -r "$OUTPUT_JSON" ]]; then
    echo "Error: Existing \"$OUTPUT_JSON\" is not a regular file or cannot be read"
    exit 1
  fi

  # Valid only when the file holds exactly one JSON value: an array whose items are all objects
  if ! jq -e -s 'length == 1 and (.[0] | type == "array" and all(type == "object"))' \
    "$OUTPUT_JSON" >/dev/null 2>&1; then
    echo "Error: Existing \"$OUTPUT_JSON\" has an invalid format (expected a JSON array of objects)"
    exit 1
  fi

  APPEND_TO_EXISTING=true
fi

if jq -e '.entries[0] | has("entries")' "$INPUT_JSON" >/dev/null 2>&1; then
  # Entire channel: multiple categories, each containing videos
  JQ_INPUT='.entries | map(.entries[])'

elif jq -e 'has("entries")' "$INPUT_JSON" >/dev/null 2>&1; then
  # Specific tab: entries are already videos
  JQ_INPUT='.entries'

else
  # Single video: the root object itself is the video
  JQ_INPUT='[.]'
fi

VIDEOS_FILTER="
$JQ_INPUT
| map({
    title,
    filename: .requested_downloads[0].filename,
    description,
    webpage_url,
    availability,
    upload_date:
      (
        if (.release_date != null and .release_date != \"\") then
          (
            .release_date[0:4]
            + \"-\"
            + .release_date[4:6]
            + \"-\"
            + .release_date[6:8]
          )
        elif (.upload_date != null and .upload_date != \"\") then
          (
            .upload_date[0:4]
            + \"-\"
            + .upload_date[4:6]
            + \"-\"
            + .upload_date[6:8]
          )
        else
          \"\"
        end
      )
  })
"

# The whole result is built before the output file is touched, so a failed conversion never
# truncates an existing file (and, when appending, the existing file is read before rewriting it)
if [[ "$APPEND_TO_EXISTING" == true ]]; then
  OUTPUT_CONTENT="$(jq --slurpfile existing "$OUTPUT_JSON" "\$existing[0] + ($VIDEOS_FILTER)" "$INPUT_JSON")"
else
  OUTPUT_CONTENT="$(jq "$VIDEOS_FILTER" "$INPUT_JSON")"
fi

printf '%s\n' "$OUTPUT_CONTENT" > "$OUTPUT_JSON"

if [[ "$APPEND_TO_EXISTING" == true ]]; then
  echo "Successfully appended videos to the existing videos json file at \"$OUTPUT_JSON\""
else
  if [[ "$APPEND" == true ]]; then
    echo "No existing videos json file found; generating a new one"
  fi
  echo "Successfully generated videos json file at \"$OUTPUT_JSON\""
fi
