#!/bin/bash
script_version="v7.1"
script_date="2026-05-12T12:16:17"
script_name="bash_typist"
error_collection_file="err.txt"
data_directory="./data"
default_exercise_file="ex01.txt"
color_red="\e[31m"
color_green="\e[32m"
color_yellow="\e[33m"
color_cyan="\e[36m"
color_no="\e[0m"
clear_screen=$'\x0c'
clear_screen="\e[2J"
clear_scroll="\e[3J"
cursor_home="\e[H"
cursor_save="\e[s"
cursor_restore="\e[u"
cursor_sart="\e[1G"
cursor_right="\e[1C"
cursor_left="\e[1D"
cursor_up="\e[1A"
cursor_down="\e[1B"
image_cr="↩" # "↩", $'\u21a9'; "↵", $'\u21b5'; "⏎", $'\u23ce'
image_space="␣" #  "␣", $'\u2423'; "·", $'\u00b7'

case ${1} in

  "--help"|"-h")
    cat <<EOH

The ${script_name} ${script_version} (${script_date})

  Usage:

    ${0} [<exercise_file>]
       Do exercise (default file ${default_exercise_file})

    ${0} -h | --help
       Show this help

    ${0} -v | --version
       Show version

EOH
    exit 0
    ;;

  "--version"|"-v")
    cat <<EOV

The ${script_name} ${script_version} (${script_date})

EOV
    exit 0
    ;;
esac

function one_line {
  cur_str=${1}
  str_length=${#cur_str}
  for (( c=0; c<$(( str_length + 1 )); c++ )); do
    chr="${cur_str:$c:1}" # Get character from original
    read -r -s -N 1 t_chr # Read keystroke
    [ -z ${start_time} ] && start_time=$(date +%s)
    [ -z ${start_time_n} ] && start_time_n=$(date +%N)
    case "${t_chr}" in
      $'\x1b') # Esc - finish programm
        finish=true
        break ;;
      $'\x08'|$'\x7f') # Backspace - correct misstype
        if [ ${c} -ne 0 ]; then # Ignore BS an start of line
          echo -ne "${cursor_left}"; echo -n "${cur_str:$(( c - 1 )):1}"; echo -ne "${cursor_left}"
          c=$(( c - 2 ))
          count=$(( count - 2 )) # compensate after itteration increment
        else
          c=$(( c - 1 ))
          continue
        fi
        ;;
      $'\x0a') # CR on right or wrong place
        if [ ${c} -lt ${str_length} ]; then
          echo -ne "${color_red}${image_cr}${color_no}"
          (( error_count++ ))
        else
          echo -ne "${color_green}${image_cr}${color_no}"
        fi
        ;;
      "${chr}") # Correct character
        echo -ne "${color_green}"; echo -n "${t_chr}"; echo -ne "${color_no}"
        ;;
      *)
        if [ "$t_chr" == $'\x20' ]; then # wrong placed space
          echo -ne "${color_red}${image_space}${color_no}"
        else # wrong character
          echo -ne "${color_red}"; echo -n "${t_chr}"; echo -ne "${color_no}"
          echo -n ${chr} >> ${data_directory}/${error_collection_file}
        fi
        (( error_count++ ))
        ;;
    esac
    (( count++ ))
  done
}

declare -a lesson_title
declare -a lesson
error_count=0
count=0
finish=false
highest_speed=0

# Parse lesson file
exercise_file=${default_exercise_file}
[ "$#" -gt 0 ] && [ -f "$1" ] && exercise_file=${1}
exercise=$(< ${exercise_file})
SAVEIFS=${IFS}
IFS=$'\n'
lines=(${exercise})
IFS=${SAVEIFS}
for (( i=0; i<${#lines[@]}; i++ ));do
  if [[ ${lines[${i}]:0:1} == "#" ]]; then
    lesson_title=("${lesson_title[@]}" "${lines[${i}]}")
  else
    lesson=("${lesson[@]}" "${lines[${i}]}")
  fi
done

# Make data directory if not exists or load historical exercise data
[ ! -d ${data_directory} ] && mkdir ${data_directory} 
# Load previous highest speed
if [ -f "${data_directory}/${exercise_file}.speed" ]; then
  source "${data_directory}/${exercise_file}.speed"
fi

echo -ne "${clear_screen}${cursor_home}"
# Print lesson header
echo
echo -ne "${color_cyan}"
for (( i=0; i<${#lesson_title[@]}; i++ ));do
  echo "${lesson_title[${i}]:1}"
done
echo -ne "${color_no}"

# Print lesson content
echo
echo -ne "${cursor_save}" # Save cursor position
echo -ne "${color_yellow}"
for (( i=0; i<${#lesson[@]}; i++ ));do
  echo "${lesson[${i}]}${image_cr}"
done
echo -ne "${color_no}"
echo -ne "${cursor_restore}" # Set cursor to start of lesson

# Do lesson
lcnt=${#lesson[@]}
for (( i=0; i<${lcnt}; i++ ));do
  one_line "${lesson[${i}]}"
  if [ "${finish}" == true ]; then
    rest=$(( lcnt - i + 0 ))
    for (( l=0; l<${rest}; l++ )); do
      echo -ne "${cursor_down}"
    done
    break
  fi
  echo
done

### Show statistic
scale="scale=2"
end_time=$(date +%s)
end_time_n=$(date +%N)
echo

acc="100"
if [ ! "$error_count" == "0" ]; then
  acc_equation="100 -((${error_count} * 100) / ${count})"
  acc=$( echo "${scale}; ${acc_equation}" | bc -l)
  echo "${error_count} errors (accuracy ${acc}%)"
  echo >> ${data_directory}/${error_collection_file}
fi

echo -n "${count} symbols typed at "
time_equation="(${end_time}.${end_time_n} - ${start_time}.${start_time_n}) / 1" #scale operate only for devision
typing_time=$( echo "${scale}; ${time_equation}" | bc -l )
printf "%(%Mm %Ss)T" "${typing_time%%.*}"
echo " (${typing_time} seconds)"

cps_equation="${count} / ${typing_time}"
typing_cps=$( echo "${scale}; ${cps_equation}" | bc -l )
echo -n "CPS: ${typing_cps}, "

wpm_equation="${typing_cps} * 60 / 5"
typing_wpm=$( echo "${scale}; ${wpm_equation}" | bc -l )
echo "WPM: ${typing_wpm} (hi: ${highest_speed})"

if (( $( echo "${acc} > 98.0" | bc -l) && $(echo "${highest_speed} < ${typing_wpm}" | bc -l) )); then
  echo
  echo "Congrftulations! New highest speed is ${typing_wpm} wpm."
  echo "highest_speed=${typing_wpm}">${data_directory}/${exercise_file}.speed
  echo "$(date --iso-8601=seconds) $(basename $exercise_file) new highest speed ${typing_wpm} wpm with accuracy ${acc} %" >> ${data_directory}/${0}.log
  echo
fi

