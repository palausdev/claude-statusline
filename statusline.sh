#!/usr/bin/env bash
# Claude Code status line script
# Shows: model | session tokens | last turn tokens | ctx used/total | % | progress bar
#
# Requirements: jq, bc
#   macOS:  brew install jq bc
#   Linux:  apt install jq bc  /  dnf install jq bc

input=$(cat)

# ANSI color codes
CYAN=$'\033[0;36m'
YELLOW=$'\033[0;33m'
GREEN=$'\033[0;32m'
RED=$'\033[0;31m'
RESET=$'\033[0m'

model=$(echo "$input" | jq -r '.model.id // "unknown"')

total_in=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
total_out=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
session_tokens=$(( total_in + total_out ))

ctx_size=$(echo "$input" | jq -r '.context_window.context_window_size // 0')

cur_in=$(echo "$input" | jq -r '.context_window.current_usage.input_tokens // 0')
cur_out=$(echo "$input" | jq -r '.context_window.current_usage.output_tokens // 0')
cur_cache_read=$(echo "$input" | jq -r '.context_window.current_usage.cache_read_input_tokens // 0')
turn_tokens=$(( cur_in + cur_out + cur_cache_read ))

used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

# Format numbers as k with 1 decimal
format_k() {
  local n=$1
  if [ "$n" -ge 1000 ]; then
    printf "%.1fk" "$(echo "scale=1; $n / 1000" | bc)"
  else
    printf "%d" "$n"
  fi
}

session_fmt=$(format_k "$session_tokens")
turn_fmt=$(format_k "$turn_tokens")

# Format ctx as used/total in k
cur_ctx=$(( cur_in + cur_cache_read ))
cur_ctx_fmt=$(format_k "$cur_ctx")
ctx_size_fmt=$(format_k "$ctx_size")

# Pick color based on percentage thresholds
pct_color() {
  local pct=$1
  if [ "$pct" -lt 50 ]; then
    printf '%s' "$GREEN"
  elif [ "$pct" -lt 80 ]; then
    printf '%s' "$YELLOW"
  else
    printf '%s' "$RED"
  fi
}

# Progress bar (20 chars wide) with threshold-based fill color
if [ -n "$used_pct" ] && [ "$ctx_size" -gt 0 ]; then
  pct_int=$(printf "%.0f" "$used_pct")
  filled=$(( pct_int * 20 / 100 ))
  empty=$(( 20 - filled ))
  fill_color=$(pct_color "$pct_int")
  bar=""
  for i in $(seq 1 $filled); do bar="${bar}█"; done
  empty_chars=""
  for i in $(seq 1 $empty); do empty_chars="${empty_chars}░"; done
  printf "${CYAN}%s${RESET} | session %s | last ${YELLOW}%s${RESET} | ctx %s/%s | %s%s%%%s | ${fill_color}%s${RESET}%s" \
    "$model" "$session_fmt" "$turn_fmt" "$cur_ctx_fmt" "$ctx_size_fmt" \
    "$fill_color" "$pct_int" "$RESET" \
    "$bar" "$empty_chars"
else
  printf "${CYAN}%s${RESET} | session %s | last ${YELLOW}%s${RESET} | ctx %s/%s | --%%  | " \
    "$model" "$session_fmt" "$turn_fmt" "$cur_ctx_fmt" "$ctx_size_fmt"
fi
