#!/bin/bash
# Status line: model name + effort level + tokens used
# "Tokens used" = input + output tokens currently counted in the context window.

input=$(cat)
model=$(echo "$input" | jq -r '.model.display_name')
effort=$(echo "$input" | jq -r '.effort.level // empty')
input_tokens=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
output_tokens=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
total_tokens=$((input_tokens + output_tokens))

if [ -n "$effort" ]; then
  printf "%s (%s) | Tokens: %d" "$model" "$effort" "$total_tokens"
else
  printf "%s | Tokens: %d" "$model" "$total_tokens"
fi