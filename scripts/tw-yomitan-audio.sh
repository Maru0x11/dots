#!/usr/bin/env nix-shell
#!nix-shell -i bash -p p7zip curl git python3
# Taiwan MOE (國語辭典簡編本) audio -> local-audio-yomichan server.
#   ./tw-audio.sh         download, extract, sort, then start the server
#   ./tw-audio.sh serve   only start the server
#
# NOTE: THIS IS FULLY AI SLOPPED BUT not slippery slope just vibe coded basically
# For yomitan native taiwanse-mandarin audio
#
set -euo pipefail
export LC_ALL=C.UTF-8

BASE="${BASE:-/home/maru/language_learning/audio/tw}"
DL="$BASE/downloads"
RAW="$BASE/extracted"
SERVER="$BASE/server"
export XDG_DATA_HOME="$BASE/data" XDG_CONFIG_HOME="$BASE/config" WO_ANKI=1
USER_FILES="$XDG_DATA_HOME/local-audio-yomichan/user_files"

MOE=https://language.moe.gov.tw/001/Upload/Files/site_content/M0001/respub/download
WORDS=dict_concised_music_www_2014_20260929.zip
CHARS=dict_concised_music_word_2014_20260929.zip
INDEX=https://raw.githubusercontent.com/g0v/moedict-data/master/dict-concised.audio.json

mkdir -p "$DL" "$RAW" "$USER_FILES/forvo_files"

fetch() {  # url; resumes partial downloads, skips finished ones
  local out="$DL/${1##*/}"
  [[ -f "$out.done" ]] && return 0
  echo "Downloading ${1##*/}"
  curl -fL --retry 5 -C - -o "$out" "$1"
  touch "$out.done"
}

extract() {  # archive name
  local dest="$RAW/${2}"
  [[ -f "$dest.done" ]] && return 0
  echo "Extracting $1"
  7z x -y -bso0 -o"$dest" "$1"
  # unpack any archives nested inside
  while IFS= read -r -d '' inner; do
    7z x -y -bso0 -o"${inner%.*}" "$inner"
    rm "$inner"
  done < <(find "$dest" -type f \( -iname '*.zip' -o -iname '*.7z' \) -print0)
  touch "$dest.done"
}

[[ -d "$SERVER/.git" ]] ||
  git clone --depth 1 https://github.com/yomidevs/local-audio-yomichan "$SERVER"

if [[ "${1:-}" != serve ]]; then
  for i in 001 002 003 004 005; do fetch "$MOE/$WORDS.$i"; done
  fetch "$MOE/$CHARS"
  fetch "$INDEX"

  extract "$DL/$WORDS.001" words
  extract "$DL/$CHARS" chars

  echo "Sorting audio"
  python3 - "$DL/dict-concised.audio.json" "$RAW" "$USER_FILES/forvo_files" <<'PY'
import json, os, re, shutil, sys
from collections import defaultdict
from pathlib import Path

index, raw, out = map(Path, sys.argv[1:])
ids, readings = {}, defaultdict(set)
for key, num in json.loads(index.read_text(encoding="utf-8")).items():
    word, _, zhuyin = key.rpartition(".")
    zhuyin = " ".join(zhuyin.split())
    ids[num] = (word, zhuyin)
    readings[word].add(zhuyin)

matched, unmatched = 0, []
for f in sorted(raw.rglob("*")):
    if f.suffix.lower() not in {".mp3", ".ogg", ".wav", ".m4a", ".flac"}:
        continue
    num = f.stem if f.stem in ids else re.split(r"[_\-. ]", f.stem)[0]
    if num not in ids:
        unmatched.append(f.name)
        continue
    word, zhuyin = ids[num]
    # words with several readings get one folder per reading
    speaker = zhuyin if len(readings[word]) > 1 else "moe"
    target = out / speaker / (word.replace("/", "／") + f.suffix.lower())
    target.parent.mkdir(parents=True, exist_ok=True)
    if not target.exists():
        try:
            os.link(f, target)       # no extra disk space
        except OSError:
            shutil.copy2(f, target)
    matched += 1

print(f"matched: {matched}  unmatched: {len(unmatched)}")
if unmatched:
    print("unmatched examples:", unmatched[:10])
if not matched:
    sys.exit("No audio matched the index. Send these filenames back to fix the script.")
PY
  # force the server to rebuild its database
  rm -f "$USER_FILES/entries.db" "$USER_FILES/entries_version.txt"
fi

echo "Server: http://127.0.0.1:5050  (Ctrl+C to stop)"
cd "$SERVER"
# Not run_server.py: its plain TCPServer lacks server_port and crashes on lookups.
exec python3 -c '
from http.server import ThreadingHTTPServer
from plugin.consts import HOSTNAME, PORT
from plugin.server import LocalAudioHandler
from plugin.db_utils import attempt_init_db
from plugin.util import attempt_init_data_dir
attempt_init_data_dir()
attempt_init_db()
ThreadingHTTPServer((HOSTNAME, PORT), LocalAudioHandler).serve_forever()
'
