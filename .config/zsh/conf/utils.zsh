# ---------- td config ----------
# default termdown flags (edit freely)
TD_FLAGS=(-a -b -c 60) # -a alt format, -b blink at end, -c red final 60s
TD_SOUND_SECTION="${TD_SOUND_SECTION:-/usr/share/sounds/freedesktop/stereo/complete.oga}"
TD_SOUND_FINAL="${TD_SOUND_FINAL:-/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga}"

# play one sound file with whatever player exists
_td_play() {
    local f=$1
    if [[ -f $f ]] && (($+commands[pw - play])); then
        pw-play "$f"
    elif [[ -f $f ]] && (($+commands[paplay])); then
        paplay "$f"
    elif [[ -f $f ]] && (($+commands[mpv])); then
        mpv --no-video --really-quiet "$f"
    else
        printf '\a'
        sleep 1
    fi
}

# short chime between sections (non-blocking)
_td_chime() { {
    _td_play "$TD_SOUND_SECTION"
    _td_play "$TD_SOUND_SECTION"
} &| }

# loud alarm that loops until you press a key
_td_alarm() {
    { while true; do
        _td_play "$TD_SOUND_FINAL"
        sleep 0.3
    done; } &|
    local pid=$!
    read -sk 1 "?ALARM! Press any key to silence... "
    pkill -P $pid 2> /dev/null
    kill $pid 2> /dev/null
    echo
}

td() {
    if [[ $1 == (-h|--help) ]]; then
        cat << 'EOF'
td DURATION [TITLE] [extra termdown flags]
  td 2h Exam
  td 50m,50m,20m Exam          sections
  td 14:30 Exam                until clock time
  td 25m Study -f big          extra flags go after the title
  td                           stopwatch
EOF
        return
    fi

    local dur="${1:-}" title="${2:-Timer}"
    local -a extra=("${@:3}")
    local -a inhibit=(systemd-inhibit --what=idle:sleep --why="termdown")

    # stopwatch
    if [[ -z $dur ]]; then
        $inhibit termdown -t "$title" "${(@)TD_FLAGS[@]:#-c}" 2> /dev/null || $inhibit termdown -t "$title"
        return
    fi

    local -a parts=("${(@s:,:)dur}")
    local total=${#parts} n=0 label p

    for p in $parts; do
        ((n++))
        label="$title"
        ((total > 1)) && label="$title [$n/$total]"

        $inhibit termdown "$p" -t "$label" "${TD_FLAGS[@]}" "${extra[@]}" || return

        if ((n < total)); then
            notify-send -u critical "$label done" "Next section starting..." 2> /dev/null
            _td_chime
        else
            notify-send -u critical "$title FINISHED" "Time's up!" 2> /dev/null
            _td_alarm
        fi
    done
}
