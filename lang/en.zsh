# boothswap — English messages (the fallback for every other language).
# A catalog is a plain zsh file that adds keys to BS_MSG. To add a language,
# copy this file to lang/<code>.zsh (e.g. pt.zsh, de.zsh), translate the values
# and keep the keys. Missing keys fall back to English. %s are printf slots.
BS_MSG+=(
  title          "Key bindings"
  col_key        "Key"
  col_fn         "Function"
  key_space      "Space"
  fn_pause       "pause (pausing adds delay)"
  fn_05          "back / forward 0.5 s"
  fn_1           "back / forward 1 s"
  fn_5           "back / forward 5 s"
  fn_vol         "volume up / down"
  fn_mute        "mute / unmute"
  fn_quit        "quit"
  mode_live      "📡 Live"
  mode_delay     "⏳ Initial delay %s s"
  prompt_title   "⏱  Initial delay"
  prompt_cancel  "any other key cancels"
  col_name       "NAME"
  col_station    "STATION"
  err_nofile     "boothswap: stations file not found: %s"
  err_header     "boothswap: %s needs a header row with the columns short_name, name (or new_name) and url"
  err_unknown    "radio: '%s' is not in %s"
  err_nompv      "boothswap: mpv is not installed"
  err_delay      "boothswap: the delay must be a number of seconds (got '%s')"
)
