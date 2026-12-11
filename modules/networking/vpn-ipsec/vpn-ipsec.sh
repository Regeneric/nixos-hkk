if [ "$EUID" -ne 0 ]; then
    exit 1
fi

operation="@operation@"
tunnels=( @tunnels@ )

case "$operation" in
    up|down)
        if [ "$#" -eq 0 ] && [ "${#tunnels[@]}" -eq 1 ]; then
            tunnel="${tunnels[0]}"
        elif [ "$#" -eq 1 ]; then
            tunnel="$1"
        else
            exit 2
        fi

        for allowed in "${tunnels[@]}"; do
            if [ "$tunnel" = "$allowed" ]; then
                exec @ipsec@ "$operation" "$tunnel"
            fi
        done

        exit 2
        ;;

    status)
        if [ "$#" -ne 0 ]; then
            exit 2
        fi

        if ! output=$(LC_ALL=C @ipsec@ statusall); then
            exit 1
        fi

        printf '%s\n' "$output" | LC_ALL=C @awk@ -v "allowed=${tunnels[*]}" -f @parser@ @config@ -
        ;;

    *)
        exit 2
        ;;
esac
