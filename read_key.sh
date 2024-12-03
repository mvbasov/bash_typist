#!/bin/bash
IFS=''; SELECT=""
while [[ "$SELECT" != $'\x0a' && "$SELECT" != $'\x20' ]]; do
  chr_name=""; chr_str=""; chr_hex=""; chr_count=0
  read -rs -N 1 SELECT
  chr_name=${SELECT}
  chr_str=${SELECT}
  chr_count=1
  chr_hex="$( echo -n $SELECT |xxd -p )"
  [[ "${SELECT}" == $'\x07' ]] && chr_name="BELL" && chr_str="bell"    # Ctrl-g
  [[ "${SELECT}" == $'\x08' ]] && chr_name="BACKSPACE" && chr_str="bs" # Ctrl-h
  [[ "${SELECT}" == $'\x7f' ]] && chr_name="BACKSPACE" && chr_str="bs"
  [[ "${SELECT}" == $'\x09' ]] && chr_name="TAB" && chr_str="\t"       # Ctrl-i
  [[ "${SELECT}" == $'\x0a' ]] && chr_name="CR" && chr_str="\n"        # Ctrl-j
  [[ "${SELECT}" == $'\x0b' ]] && chr_name="LF" && chr_str="\r"        # Ctrl-k
  [[ "${SELECT}" == $'\x0c' ]] && chr_name="CLRSCR" && chr_str="clr"   # Ctrl-l
  [[ "${SELECT}" == $'\x20' ]] && chr_name="SPACE" && chr_str=" "
  if [[ "${SELECT}" == $'\x1b' ]]; then
     read -t 0.01 -rsn5 SELECT_EXTENDED
     chr_hex="1b$( echo -n ${SELECT_EXTENDED} |xxd -p )"
     chr_str="\e$SELECT_EXTENDED"
     se_lenght=${#SELECT_EXTENDED}
     chr_count=$(( chr_count + se_lenght ))
     case "${SELECT_EXTENDED}" in
       "[A"        ) chr_name="UP"     ;;
       "[B"        ) chr_name="DOWN"   ;;
       "[D"        ) chr_name="LEFT"   ;;
       "[C"        ) chr_name="RIGHT"  ;;
       "[P"|"[3~"  ) chr_name="DEL"    ;;
       "[4h"|"[2~" ) chr_name="INS"    ;;
       "[4~"|"[F"  ) chr_name="END"    ;;
       "[H"|"[1~"  ) chr_name="HOME"   ;;
       "[5~"       ) chr_name="PGUP"   ;;
       "[6~"       ) chr_name="PGDOWN" ;;
       "OP"|"[[A"  ) chr_name="F1"     ;;
       "OQ"|"[[B"  ) chr_name="F2"     ;;
       "OR"|"[[C"  ) chr_name="F3"     ;;
       "OS"|"[[D"  ) chr_name="F4"     ;;
       "[15~"|"[[E") chr_name="F5"     ;;
       "[17~"      ) chr_name="F6"     ;;
       "[18~"      ) chr_name="F7"     ;;
       "[19~"      ) chr_name="F8"     ;;
       "[20~"      ) chr_name="F9"     ;;
       "[21~"      ) chr_name="F10"    ;;
       "[23~"      ) chr_name="F11"    ;;
       "[24~"      ) chr_name="F12"    ;;
       ""          ) chr_name="ESCAPE" ;;  # Ctrl-[
       *) chr_name="???" ;;
     esac
  fi
  echo "Key: <${chr_name}>/\"${chr_str}\"/0x${chr_hex}/${chr_count}"
done

