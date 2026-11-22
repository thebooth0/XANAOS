######### Ajouts perso #########

sshold(){
    podman run --rm -it alpine sh -c 'apk add --no-cache openssh-client >/dev/null && ssh "$0" -o KexAlgorithms=+diffie-hellman-group14-sha1 -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedKeyTypes=+ssh-rsa' "$1"
}

tracert(){
    traceroute "$@"
}

nnao(){
    nano "$@"
}

sshtunnel(){
    ssh -fND 127.0.0.1:3000 "$@"
}