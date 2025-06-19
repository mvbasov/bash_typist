#!/bin/bash

charset=" " # because 0 never (or rare) generated as random
charset="${charset}abcdefjhigklmnopqrstuvwxyz"
charset="${charset}abcdefjhigklmnopqrstuvwxyz"
charset="${charset}abcdefjhigklmnopqrstuvwxyz"
#charset="${charset}(),./;'\":-?!"
charset="${charset}0123456789"
charset="${charset}$( cat data/err.txt | tr -d '\r\n' | sed -e 's/\(.\)\1/\1/g' )"

function get_random {
  echo $(( 1 +$RANDOM % $1 ))
}

file_name="ex_random.txt"
echo "# The Random generated this" >${file_name}
echo >>${file_name}

c_size=${#charset}
for (( l=0; l<5; l++ )); do
  for (( g=0; g<5; g++ )); do
    [[ "$g" -ne 0 ]] && echo -ne " " >>${file_name}
    for (( c=0; c<5; c++ )); do
      rrr=$(get_random $(( $c_size - 1)) )
      echo -en "${charset:$rrr:1}" >> ${file_name}
    done
  done
  echo >>${file_name}
done
echo >>${file_name}
if [[ "${1}" == "-v" ]]; then
  echo "The charset was: '${charset}'"
  cat ${file_name}
fi
