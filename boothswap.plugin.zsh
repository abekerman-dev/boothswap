# boothswap — swap the TV booth for a radio call, in sync.
#
# Plays an internet radio stream with mpv, optionally delayed so the radio
# commentary lines up with a live TV / streaming picture.
#
#   radio <station>              live, no delay
#   radiosync <station> [secs]   delayed; asks for a starting delay when secs is omitted
#   radiodelay <url> [secs]      any stream URL (0 s by default)
#
# Config (environment variables, all optional):
#   BOOTHSWAP_STATIONS   stations CSV   (default: ~/.config/boothswap/stations.csv)
#   BOOTHSWAP_LANG       UI language    (default: from LC_ALL / LC_MESSAGES / LANG; fallback: en)
#   BOOTHSWAP_PIVOTS     three starting delays offered by radiosync, in seconds (default: "5 10 15")
#
# https://github.com/abekerman-dev/boothswap — MIT License

: ${BOOTHSWAP_STATIONS:=${XDG_CONFIG_HOME:-$HOME/.config}/boothswap/stations.csv}
: ${BOOTHSWAP_PIVOTS:=5 10 15}
BOOTHSWAP_DIR="${${(%):-%x}:A:h}"
typeset -gA BS_MSG

# ── i18n ────────────────────────────────────────────────────────────────────
# English is always loaded first, then the selected language on top of it, so a
# catalog that misses a key falls back to English. To add a language, drop a
# lang/<code>.zsh next to lang/en.zsh (see it for the keys).
_bs_load_lang() {
  local l="${BOOTHSWAP_LANG:-${LC_ALL:-${LC_MESSAGES:-${LANG:-en}}}}"
  l="${l%%[_.@]*}"
  l="${l:l}"
  l="${l//[^a-z-]/}"
  [[ -n $l && -r $BOOTHSWAP_DIR/lang/$l.zsh ]] || l=en
  BS_MSG=()
  source "$BOOTHSWAP_DIR/lang/en.zsh"
  [[ $l == en ]] || source "$BOOTHSWAP_DIR/lang/$l.zsh"
}

# _bs_t <key> [printf args…] — print a translated message (no newline)
_bs_t() { printf -- "${BS_MSG[$1]}" "${@:2}"; }

# _bs_w <text> — display width in $REPLY (the emoji used in the UI take 2 columns)
_bs_w() {
  local s="$1" wide="${1//[^⏪⏩⏫⏬📡⏳]/}"
  REPLY=$(( ${#s} + ${#wide} ))
}

# ── stations ────────────────────────────────────────────────────────────────
# The CSV needs a header row with the columns short_name, name (or new_name) and
# url, in any order and with any extra columns. Lines starting with # are
# ignored, and so are rows with an empty short_name.
# Prints "name<TAB>short_name<TAB>url" lines sorted by name.
_bs_stations() {
  local f="$BOOTHSWAP_STATIONS" header line
  if [[ ! -r $f ]]; then
    _bs_load_lang
    print -u2 -r -- "$(_bs_t err_nofile "$f")"
    return 1
  fi
  local -a cols fields
  IFS= read -r header < "$f"
  header="${header%$'\r'}"
  cols=("${(@s:,:)header}")
  local i_s="${cols[(Ie)short_name]}" i_u="${cols[(Ie)url]}" i_n="${cols[(Ie)name]}"
  (( i_n )) || i_n="${cols[(Ie)new_name]}"
  if (( ! i_s || ! i_n || ! i_u )); then
    _bs_load_lang
    print -u2 -r -- "$(_bs_t err_header "$f")"
    return 1
  fi
  tail -n +2 "$f" | while IFS= read -r line || [[ -n $line ]]; do
    line="${line%$'\r'}"
    [[ -z $line || $line == \#* ]] && continue
    fields=("${(@s:,:)line}")
    [[ -n ${fields[i_s]} ]] || continue
    print -r -- "${fields[i_n]}"$'\t'"${fields[i_s]}"$'\t'"${fields[i_u]}"
  done | LC_ALL=C sort -t$'\t' -k1,1
}

# Sets $reply = (name url) for a short_name
_bs_lookup() {
  local out line
  local -a f
  reply=()
  out="$(_bs_stations)" || return 1
  for line in "${(@f)out}"; do
    f=("${(@ps:\t:)line}")
    if [[ ${f[2]} == "$1" ]]; then
      reply=("${f[1]}" "${f[3]}")
      return 0
    fi
  done
  _bs_load_lang
  print -u2 -r -- "$(_bs_t err_unknown "$1" "$BOOTHSWAP_STATIONS")"
  return 1
}

_bs_list() {
  local out line
  local -a f
  out="$(_bs_stations)" || return 1
  _bs_load_lang
  printf '%-12s %s\n' "${BS_MSG[col_name]}" "${BS_MSG[col_station]}"
  for line in "${(@f)out}"; do
    f=("${(@ps:\t:)line}")
    printf '%-12s %s\n' "${f[2]}" "${f[1]}"
  done
}

# ── on-screen key help ──────────────────────────────────────────────────────
# _bs_keys live | _bs_keys delay <secs> — prints the key table and, under it, a
# rule labelled with the mode so the help is visually apart from mpv's output.
_bs_keys() {
  _bs_load_lang
  local -a keys fns K F
  keys=("${BS_MSG[key_space]}" "Ctrl + ⏪ / ⏩" "Shift + ⏪ / ⏩" "⏪ / ⏩" "⏫ / ⏬" "m" "q")
  fns=("${BS_MSG[fn_pause]}" "${BS_MSG[fn_05]}" "${BS_MSG[fn_1]}" "${BS_MSG[fn_5]}" "${BS_MSG[fn_vol]}" "${BS_MSG[fn_mute]}" "${BS_MSG[fn_quit]}")
  K=("${BS_MSG[col_key]}" "${keys[@]}")
  F=("${BS_MSG[col_fn]}" "${fns[@]}")

  local s kw=0 fw=0 i padn pk pf
  for s in "${K[@]}"; do _bs_w "$s"; (( REPLY > kw )) && kw=$REPLY; done
  for s in "${F[@]}"; do _bs_w "$s"; (( REPLY > fw )) && fw=$REPLY; done
  local n1=$(( kw + 2 )) n2=$(( fw + 2 ))
  local top="┌${(l:$n1::─:)}┬${(l:$n2::─:)}┐"
  local mid="├${(l:$n1::─:)}┼${(l:$n2::─:)}┤"
  local bot="└${(l:$n1::─:)}┴${(l:$n2::─:)}┘"

  print
  print -r -- "⌨️  ${BS_MSG[title]}"
  print
  print -r -- "$top"
  for (( i = 1; i <= $#K; i++ )); do
    _bs_w "${K[i]}"; padn=$(( kw - REPLY )); pk="${(l:$padn:: :)}"
    _bs_w "${F[i]}"; padn=$(( fw - REPLY )); pf="${(l:$padn:: :)}"
    print -r -- "│ ${K[i]}${pk} │ ${F[i]}${pf} │"
    (( i == 1 )) && print -r -- "$mid"
  done
  print -r -- "$bot"
  print

  local label head tot=$(( kw + fw + 7 ))
  if [[ $1 == delay ]]; then label="$(_bs_t mode_delay "$2")"; else label="${BS_MSG[mode_live]}"; fi
  head="━━ ${label} "
  _bs_w "$head"; padn=$(( tot - REPLY ))
  print -r -- "${head}${(l:$padn::━:)}"
}

# ── commands ────────────────────────────────────────────────────────────────
# radiodelay <url> [secs] — mpv on any stream URL; mpv stays silent for <secs>
# first (see mpv/start-delay.lua) while it keeps buffering the live stream.
radiodelay() {
  _bs_load_lang
  if (( ! $# )); then print -u2 -r -- "usage: radiodelay <url> [secs]"; return 1; fi
  if (( ! $+commands[mpv] )); then print -u2 -r -- "$(_bs_t err_nompv)"; return 1; fi
  local url="$1" delay="${2:-0}"
  if [[ $delay != <->(.<->|) ]]; then print -u2 -r -- "$(_bs_t err_delay "$delay")"; return 1; fi
  mpv --no-video --cache=yes --demuxer-max-bytes=50MiB --demuxer-max-back-bytes=50MiB \
      --script="$BOOTHSWAP_DIR/mpv/start-delay.lua" \
      --input-conf="$BOOTHSWAP_DIR/mpv/input.conf" \
      --script-opts=start-delay="$delay" "$url"
}

# radio [station] — live, no delay; no argument lists the stations
radio() {
  if (( ! $# )); then _bs_list; return; fi
  _bs_lookup "$1" || { _bs_list; return 1; }
  _bs_keys live
  print -r -- "▶ ${reply[1]}"
  radiodelay "${reply[2]}" 0
}

# radiosync [station] [secs] — delayed; without secs, asks for a starting delay
radiosync() {
  if (( ! $# )); then _bs_list; return; fi
  _bs_lookup "$1" || { _bs_list; return 1; }
  _bs_load_lang
  local d="$2" k
  if [[ -z $d ]]; then
    local -a p=( ${=BOOTHSWAP_PIVOTS} )
    (( $#p == 3 )) || p=(5 10 15)
    print
    print -r -- "${BS_MSG[prompt_title]}"
    printf '   1️⃣  %2s s\n' "${p[1]}"
    printf '   2️⃣  %2s s\n' "${p[2]}"
    printf '   3️⃣  %2s s\n' "${p[3]}"
    print -r -- "   ·  ${BS_MSG[prompt_cancel]}"
    print
    print -n -- "❯ "
    read -k1 k; print
    case $k in
      1) d="${p[1]}" ;;
      2) d="${p[2]}" ;;
      3) d="${p[3]}" ;;
      *) return 1 ;;
    esac
  fi
  _bs_keys delay "$d"
  print -r -- "▶ ${reply[1]}"
  radiodelay "${reply[2]}" "$d"
}

# ── tab completion (needs compinit; oh-my-zsh queues compdef for you) ───────
_boothswap_complete() {
  local out line
  local -a f stations
  out="$(_bs_stations 2>/dev/null)" || return 1
  for line in "${(@f)out}"; do
    f=("${(@ps:\t:)line}")
    stations+=("${f[2]}:${f[1]}")
  done
  _describe 'station' stations
}
(( $+functions[compdef] )) && compdef _boothswap_complete radio radiosync
