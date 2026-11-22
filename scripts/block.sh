#!/bin/bash

#!/bin/bash

set -u

DEFAULT_WEBSITES=(
    "www.instagram.com"
    "www.reddit.com"
)

if [ "$EUID" -ne 0 ]; then
    echo "Error: This script must be run as root (or with sudo)." >&2
    exit 1
fi

if [ "$#" -eq 0 ]; then
    operation="--block"
    targets=("${DEFAULT_WEBSITES[@]}")
elif [ "$#" -eq 1 ]; then
    operation="$1"
    targets=("${DEFAULT_WEBSITES[@]}")
else
    operation="$1"
    shift
    targets=("$@")
fi

if [[ "$operation" != "--block" && "$operation" != "--unblock" ]]; then
    echo "Error: Unknown operation '$operation'. Use --block or --unblock." >&2
    echo "Usage: $0 [--block|--unblock] [website1 website2 ...]" >&2
    exit 1
fi

for site in "${targets[@]}"; do
    # Escape dots for regex matching and match whole hostnames on 127.0.1.1 lines
    escaped_site="${site//./\\.}"

    if [[ "$operation" == "--block" ]]; then
        if grep -Eq "^127\.0\.1\.1[[:space:]]+${escaped_site}([[:space:]]|$)" /etc/hosts; then
            echo "$site is already blocked."
        else
            echo "127.0.1.1  $site" >> /etc/hosts
            echo "Blocked $site successfully."
        fi
    elif [[ "$operation" == "--unblock" ]]; then
        if grep -Eq "^127\.0\.1\.1[[:space:]]+${escaped_site}([[:space:]]|$)" /etc/hosts; then
            sed -i -E "/^127\.0\.1\.1[[:space:]]+${escaped_site}([[:space:]]|$)/d" /etc/hosts
            echo "Unblocked $site successfully."
        else
            echo "$site was not found in /etc/hosts."
        fi
    fi
done

if command -v resolvectl >/dev/null 2>&1; then
    resolvectl flush-caches
fi
