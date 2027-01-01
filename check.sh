#!/bin/sh
# Checks a deployed server from the outside.
# Usage: ./check.sh <server-ip> [domain]
#        CURL_OPTS=-k ./check.sh ...   when the certificate is self-signed
set -u
ip=${1:?usage: ./check.sh <server-ip> [domain]}
domain=${2:-$(echo "$ip" | tr . -).sslip.io}
failed=0

check() { # name, expected, actual
	case $3 in
		*"$2"*) echo "ok    $1" ;;
		*) echo "FAIL  $1: expected '$2'"; failed=1 ;;
	esac
}

fetch() { # host, scheme, extra curl options
	host=$1 scheme=$2; shift 2
	# shellcheck disable=SC2086
	curl -sS --max-time 20 ${CURL_OPTS:-} --resolve "$host:80:$ip" --resolve "$host:443:$ip" "$@" "$scheme://$host/" 2>&1
}

check "site answers over HTTPS" "wp-content" "$(fetch "$domain" https)"
check "pma.$domain is phpMyAdmin" "phpMyAdmin" "$(fetch "pma.$domain" https)"
check "HTTP redirects to HTTPS" "https://$domain" "$(fetch "$domain" http -o /dev/null -w '%{redirect_url}')"

# Plain TCP connections. Python is already there, because Ansible needs it.
open=$(python3 -c '
import socket, sys
for port in (21, 22, 25, 80, 443, 2375, 3306, 8000, 8080, 9000, 33060):
    try:
        socket.create_connection((sys.argv[1], port), timeout=2).close()
        print(port, end=" ")
    except OSError:
        pass
' "$ip")
check "only 22, 80 and 443 are open" "[22 80 443 ]" "[$open]"
exit $failed
