#!/usr/bin/env bash
# Работает в отдельном Xvfb в GitHub Actions с демонстрационной БД.
set -eu
mkdir -p screenshots
export PS1='\[\e[1;32m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\W\[\e[0m\]\$ '
terminal() {
  xterm -u8 +lc -fa "DejaVu Sans Mono" -fs 18 -geometry "$1+0+0" \
    -bg '#2C001E' -fg '#F4F4F4' -b 14 -sl 500 \
    -xrm 'XTerm*VT100.translations: #override <Key>F9: scroll-back(14,line)' \
    -e /bin/bash --noprofile --norc -i &
  pid=$!
  w=$(timeout 20 xdotool search --sync --onlyvisible --class XTerm | head -1)
  test -n "$w"
  xdotool windowfocus "$w"
  sleep 1
}
enter() {
  xdotool type --delay 35 "$1"
  xdotool key Return
  sleep 0.6
}
capture() {
  # Прокручиваем ровно на повторяющееся меню, без обработки снимка.
  xdotool key F9
  sleep 0.4
  import -window "$w" "screenshots/$1.png"
}
finish() {
  enter 0
  enter exit
  wait "$pid"
}
terminal 56x23
enter ./autoservice
enter 4
enter 1
capture invoice
finish
terminal 62x27
enter ./autoservice
enter 3
enter 10
enter 7
printf 'да' | xclip -selection primary
sleep 0.3
xdotool key shift+Insert
xdotool key Return
sleep 0.6
enter 3
capture closed
finish
