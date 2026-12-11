if [ "$#" -ne 0 ]; then
    exit 2
fi

if [ "$EUID" -ne 0 ]; then
    exit 1
fi

operation="@operation@"

case "$operation" in
    up|down)
        exec @ipsec@ "$operation" conpeek-prod
        ;;

    status)
        if ! output=$(LC_ALL=C @ipsec@ statusall 2>/dev/null); then
            printf '%s\n' "error"
            exit 1
        fi

        printf '%s\n' "$output" | @awk@ '
            /^[[:space:]]*Security Associations \(/ {
                valid = 1
            }

            /^[[:space:]]*conpeek-prod\{[0-9]+\}:[[:space:]]+INSTALLED/ {
                connected = 1
            }

            /^[[:space:]]*conpeek-prod\[[0-9]+\]:[[:space:]]+CONNECTING/ {
                connecting = 1
            }

            /^[[:space:]]*conpeek-prod\[[0-9]+\]:/ {
                ike = 1
            }

            END {
                if (!valid) {
                    print "error"
                    exit 1
                } else if (connected) {
                    print "connected"
                } else if (connecting) {
                    print "connecting"
                } else if (ike) {
                    print "degraded"
                } else {
                    print "disconnected"
                }
            }
        '
        ;;

    *)
        exit 2
        ;;
esac
