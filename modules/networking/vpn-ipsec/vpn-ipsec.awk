function add(list, value) {
    if (value == "" || index(" / " list " / ", " / " value " / "))
        return list

    return list == "" ? value : list " / " value
}

function encryption(token, bits) {
    token = tolower(token)

    if (token ~ /^aes(128|192|256)gcm(8|12|16)?$/) {
        bits = substr(token, 4, 3)
        return "AES-" bits "-GCM"
    }

    if (token ~ /^aes_gcm_(8|12|16)_(128|192|256)$/)
        return "AES-" substr(token, length(token)-2) "-GCM"

    if (token ~ /^aes(128|192|256)$/ || token ~ /^aes_cbc_(128|192|256)$/)
        return "AES-" substr(token, length(token)-2) "-CBC"

    if (token ~ /^chacha20_?poly1305$/)
        return "ChaCha20-Poly1305"

    return ""
}

function dhGroup(token) {
    token = tolower(token)

    gsub(/_/, "", token)

    if (token == "x25519")
        token = "curve25519"

    if (token == "x448")
        token = "curve448"

    if (token in groups)
        return toupper(token) " (" groups[token] ")"

    return ""
}

BEGIN {
    total = split(allowed, names, " ")

    for (i = 1; i <= total; i++)
        permitted[names[i]] = 1

    groups["modp1024"]   = 2
    groups["modp1536"]   = 5
    groups["modp2048"]   = 14
    groups["modp3072"]   = 15
    groups["modp4096"]   = 16
    groups["modp6144"]   = 17
    groups["modp8192"]   = 18
    groups["ecp256"]     = 19
    groups["ecp384"]     = 20
    groups["ecp521"]     = 21
    groups["ecp192"]     = 25
    groups["ecp224"]     = 26
    groups["curve25519"] = 31
    groups["curve448"]   = 32
}

FILENAME != "-" {
    if ($1 == "conn") {
        current = ($2 in permitted) ? $2 : ""

        if (current != "")
            configured[current] = 1

        next
    }

    if ($1 == "config" || $1 == "ca")
        current = ""

    if (current == "")
        next

    key = $0

    sub(/=.*/, "", key)
    gsub(/[[:space:]]/, "", key)

    if (key != "keyexchange" && key != "ike" && key != "esp")
        next

    value = $0

    sub(/^[^=]*=/, "", value)
    gsub(/[[:space:]!]/, "", value)

    if (key == "keyexchange") {
        protocol[current] = toupper(value)
    } else {
        n = split(value, tokens, /[,-]/)

        for (i = 1; i <= n; i++) {
            if (key == "ike")
                cfgDH[current] = add(cfgDH[current], dhGroup(tokens[i]))
            else
                cfgEnc[current] = add(cfgEnc[current], encryption(tokens[i]))
        }
    }

    next
}

/^[[:space:]]*Security Associations \(/ {
    valid = 1
    next
}

valid && /^[[:space:]]*[a-zA-Z0-9][a-zA-Z0-9_-]*\[[0-9]+\]:/ {
    line = $0
    sub(/^[[:space:]]*/, "", line)

    id = line
    sub(/:.*/, "", id)

    name = id
    sub(/\[.*/, "", name)

    if (!(name in permitted))
        next

    sub(/^[^:]*:[[:space:]]*/, "", line)

    if (line ~ /^ESTABLISHED([[:space:]]|$)/)
        established[id] = 1

    if (line ~ /^CONNECTING([[:space:]]|$)/)
        connecting[name] = 1

    if (line ~ /^(ESTABLISHED|CONNECTING|REKEYING|DELETING|CREATED|PASSIVE|REKEYED)([[:space:]]|$)/)
        ike[name] = 1

    if (established[id] && line ~ /^IKE proposal:/) {
        sub(/^IKE proposal:[[:space:]]*/, "", line)

        n = split(line, tokens, /[\/[:space:]]+/)

        for (i = 1; i <= n; i++)
            liveDH[name] = add(liveDH[name], dhGroup(tokens[i]))
    }

    next
}

valid && /^[[:space:]]*[a-zA-Z0-9][a-zA-Z0-9_-]*\{[0-9]+\}:/ {
    line = $0
    sub(/^[[:space:]]*/, "", line)

    id = line
    sub(/:.*/, "", id)

    name = id
    sub(/\{.*/, "", name)

    if (!(name in permitted))
        next

    sub(/^[^:]*:[[:space:]]*/, "", line)

    if (line ~ /^INSTALLED([,[:space:]]|$)/) {
        installed[id] = 1
        connected[name] = 1
    }

    if (installed[id] && line ~ /bytes_i/) {
        n = split(line, tokens, /[\/,[:space:]]+/)

        for (i = 1; i <= n; i++)
            liveEnc[name] = add(liveEnc[name], encryption(tokens[i]))
    }

    next
}

END {
    if (!valid)
        exit 1

    for (i = 1; i <= total; i++)
        if (!(names[i] in configured))
            exit 1

    printf "{\"tunnels\":["

    for (i = 1; i <= total; i++) {
        name = names[i]

        state = connected[name] ? "connected" : (connecting[name] ? "connecting" : (ike[name] ? "degraded" : "disconnected"))

        enc = connected[name] ? liveEnc[name] : cfgEnc[name]
        dh  = connected[name] ? liveDH[name] : cfgDH[name]

        proto = protocol[name]

        if (proto != "IKEV1" && proto != "IKEV2")
            proto = "Unknown"
        else
            proto = substr(proto, 1, 3) "v" substr(proto, 5)

        printf "%s{\"name\":\"%s\",\"state\":\"%s\",\"protocol\":\"%s\",\"encryption\":\"%s\",\"dh\":\"%s\"}", (i > 1 ? "," : ""), name, state, proto, enc, dh
    }

    print "]}"
}
