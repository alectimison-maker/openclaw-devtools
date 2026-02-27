#!/usr/bin/env bash
set -euo pipefail

TOPIC=""
DESC=""
OWNER="alectimison-maker"
SEQ="01"
DATE_UTC="$(date -u +%Y%m%d)"
ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT_DIR="$ROOT_DIR/out"
TEMPLATE_DIR="$ROOT_DIR/templates/default"

usage() {
  cat <<USAGE
Usage: $0 --topic "Topic Name" [--desc "Description"] [--owner "owner"] [--seq "01"]
USAGE
}

slugify() {
  local input="$1"
  echo "$input" \
    | tr '[:upper:]' '[:lower:]' \
    | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//; s/-+/-/g'
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --topic)
      TOPIC="${2:-}"
      shift 2
      ;;
    --desc)
      DESC="${2:-}"
      shift 2
      ;;
    --owner)
      OWNER="${2:-}"
      shift 2
      ;;
    --seq)
      SEQ="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown arg: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ -z "$TOPIC" ]]; then
  echo "--topic is required" >&2
  usage
  exit 1
fi

TOPIC_SLUG="$(slugify "$TOPIC")"
if [[ -z "$TOPIC_SLUG" ]]; then
  echo "Topic resolves to empty slug" >&2
  exit 1
fi

REPO_NAME="corgi-lab-${TOPIC_SLUG}-${DATE_UTC}-${SEQ}"
REPO_NAME="${REPO_NAME:0:64}"

TARGET_DIR="$OUT_DIR/$REPO_NAME"
if [[ -e "$TARGET_DIR" ]]; then
  echo "Target already exists: $TARGET_DIR" >&2
  exit 1
fi

mkdir -p "$TARGET_DIR"
cp -r "$TEMPLATE_DIR/." "$TARGET_DIR/"

cat > "$TARGET_DIR/README.md" <<README
# $REPO_NAME

$DESC

## Quick start

- Fill project purpose
- Add implementation
- Push with generated commands below
README

cat > "$TARGET_DIR/.gitignore" <<GITIGNORE
node_modules/
.env
.DS_Store
GITIGNORE

echo "✅ Scaffold generated: $TARGET_DIR"
echo

echo "Next commands:"
cat <<CMDS
git -C "$TARGET_DIR" init
git -C "$TARGET_DIR" add .
git -C "$TARGET_DIR" commit -m "chore: bootstrap $REPO_NAME"
gh repo create "$OWNER/$REPO_NAME" --private --source "$TARGET_DIR" --push --description "${DESC:-$TOPIC}"
CMDS
