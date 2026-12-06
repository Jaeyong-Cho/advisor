#!/bin/bash
# Status line modeled on the oh-my-zsh token-light prompt.
input=$(cat)
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
[ -z "$cwd" ] && cwd=$(pwd)
short="${cwd/#$HOME/~}"

c() { printf '\033[38;2;%d;%d;%dm' "$((16#${1:0:2}))" "$((16#${1:2:2}))" "$((16#${1:4:2}))"; }
R=$'\033[0m'
BLUE=$(c 315270); MUTED=$(c 504b44); ACCENT=$(c 863716); GREEN=$(c 365a33); RED=$(c ad5253)
SEP=" ${MUTED}│${R} "

out="${BLUE}$(whoami)${R} ${MUTED}at${R} ${ACCENT}${short}${R}"

branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null || git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
if [ -n "$branch" ]; then
  out="$out${SEP}${GREEN}git:${R}${branch}"
  [ -n "$(git -C "$cwd" --no-optional-locks status --porcelain 2>/dev/null | head -n1)" ] && out="$out ${RED}✗${R}"
fi

model=$(echo "$input" | jq -r '.model.display_name // empty')
effort=$(echo "$input" | jq -r '.effort.level // empty')
ctx=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
five=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
week=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
five_reset=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
week_reset=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')
# resets_at is Unix epoch seconds; -r is BSD date, -d is GNU date.
at() { [ -n "$1" ] && printf ' (%s)' "$(date -r "$1" "+$2" 2>/dev/null || date -d "@$1" "+$2")"; }

[ -n "$model" ] && out="$out${SEP}${MUTED}${model}${effort:+ ($effort)}${R}"
[ -n "$ctx" ] && out="$out${SEP}${MUTED}ctx:$(printf '%.0f' "$ctx")%${R}"
[ -n "$five" ] && out="$out${SEP}${MUTED}5h:$(printf '%.0f' "$five")%$(at "$five_reset" %H:%M)${R}"
[ -n "$week" ] && out="$out${SEP}${MUTED}7d:$(printf '%.0f' "$week")%$(at "$week_reset" '%a %H:%M')${R}"

out="$out${SEP}${MUTED}$(date +%H:%M)${R}"
out="$out ${ACCENT}❯${R}"
printf '%s' "$out"
