#!/bin/bash

active_window=$(hyprctl -j activewindow | jq -r '.workspace.name')
active_workspace=$(hyprctl -j activeworkspace | jq -r '.name')

if [[ "$active_window" == $1 ]]; then
    hyprctl dispatch "hl.dsp.move({
      workspace = $active_workspace,
      follow = false,
    })"
else
    hyprctl dispatch "hl.dsp.move({
      workspace = $1,
      follow = false,
    })"
fi
