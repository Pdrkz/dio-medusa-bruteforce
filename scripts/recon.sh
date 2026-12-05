#!/bin/bash
# Reconhecimento inicial do alvo (Metasploitable 2)
# Uso: ./recon.sh <IP_DO_ALVO>

TARGET="${1:-192.168.56.102}"

echo "[*] Varredura de portas e serviços em $TARGET"
nmap -sV -p 21,22,80,139,445 "$TARGET"

echo "[*] Enumeração de usuários/shares via SMB (enum4linux)"
enum4linux -a "$TARGET" | tee enum4linux_output.txt
