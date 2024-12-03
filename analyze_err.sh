#!/bin/bash
cat err.txt | tr -d '\r\n' | sed -e 's/\(.\)\1/\1/g'| sed 's/./&\n/g' | sort | uniq -ic | sort -rn
