#!/bin/bash

TARGET_DIR="${1:-$PWD}"

if [ -d "$TARGET_DIR" ]; then
    wezterm start --cwd "$TARGET_DIR"
else
    wezterm start
fi