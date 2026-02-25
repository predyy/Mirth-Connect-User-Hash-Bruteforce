#!/bin/bash

if [ $# -ne 2 ]; then
    echo "Usage: $0 <base64_hash> <wordlist_path>"
    echo "Example: $0 'u/+LBBOUnadiyFBsMOoIDPLbUR0rk59kEkPU17itdrVWA/kLMt3w+w==' ~/Desktop/rockyou.txt"
    exit 1
fi

BASE64_HASH="$1"
WORDLIST="$2"

# Check if wordlist exists
if [ ! -f "$WORDLIST" ]; then
    echo "[-] Wordlist not found: $WORDLIST"
    exit 1
fi

echo "[*] Processing Mirth Connect hash..."
echo "[*] Base64: $BASE64_HASH"

# Decode base64 to binary
DECODED=$(echo -n "$BASE64_HASH" | base64 -d 2>/dev/null)

if [ -z "$DECODED" ]; then
    echo "[-] Failed to decode base64"
    exit 1
fi

# Extract salt (first 8 bytes) and hash (remaining 32 bytes)
SALT=$(echo -n "$DECODED" | head -c 8 | base64 | tr -d '\n')
HASH=$(echo -n "$DECODED" | tail -c 32 | base64 | tr -d '\n')

# Create hashcat format
HASHCAT_HASH="sha256:600000:$SALT:$HASH"

echo "[+] Hashcat format: $HASHCAT_HASH"
echo ""

# Check if hashcat is installed
if ! command -v hashcat &> /dev/null; then
    echo "[-] hashcat not found. Please install hashcat first."
    echo "[*] You can run hashcat manually with:"
    echo "    hashcat -m 10900 '$HASHCAT_HASH' $WORDLIST"
    exit 1
fi

echo "[*] Running hashcat with mode 10900 (PBKDF2-HMAC-SHA256)..."
echo ""

# Run hashcat directly with the hash string
hashcat -m 10900 -a 0 "$HASHCAT_HASH" "$WORDLIST"

# Check hashcat exit status
if [ $? -eq 0 ]; then
    echo ""
    echo "[+] Hashcat completed successfully"
    echo "[*] Showing cracked passwords:"
    hashcat -m 10900 "$HASHCAT_HASH" --show
else
    echo "[-] Hashcat failed or was interrupted"
fi
