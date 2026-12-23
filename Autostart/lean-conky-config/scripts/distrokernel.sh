#!/bin/bash

echo "$(hostnamectl | grep "Operating System" | cut -d ':' -f 2 | awk '{print $1, "Linux", $3}' | xargs) $(uname -r)"