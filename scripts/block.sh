#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "Error: This script must be run as root (or with sudo)." >&2
    exit 1
fi

if [ "$#" -lt 2 ]; then
    echo "Error: Too few arguments."
    echo "Usage: $0 <operation> <website>"
    exit 1  
fi

if [[ "$1" == "--block" ]]; then
    grep -q "$2" /etc/hosts || sed -i "\$a 127.0.1.1  $2" /etc/hosts 
    echo "Blocked $2 successfully."

elif [[ "$1" == "--unblock" ]]; then
    sed -i "/$2/d" /etc/hosts   
    echo "Unblocked $2 successfully."
else
    echo "Error: Unknown operation '$1'. Use --block or --unblock." >&2
    exit 1
fi

resolvectl flush-caches
