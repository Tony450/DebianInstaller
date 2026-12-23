#!/bin/bash

if ! command -v apt >/dev/null 2>&1; then
    for line in $(ifconfig | grep -n -E "eth|enp|eno|wlan|wlp" | grep -v "ether" | grep -Eo '^[^:]+'); do

        ifconfig | head -n $(($line+1)) | tail -1 | grep "inet " | awk '{print $2}'

    done
else
    for line in $(/usr/sbin/ifconfig | grep -n -E "eth|enp|eno|wlan|wlp" | grep -v "ether" | grep -Eo '^[^:]+'); do

        /usr/sbin/ifconfig | head -n $(($line+1)) | tail -1 | grep "inet " | awk '{print $2}'

    done
fi
