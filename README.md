# Mirth Connect User Hash Bruteforce

Small helper script to convert a Mirth Connect user hash (base64) into Hashcat PBKDF2-SHA256 format and run a wordlist attack.

## Usage

```bash
./mirth.sh <base64_hash> <wordlist_path>
```

Example:

```bash
./mirth.sh 'u/+LBBOUnadiyFBsMOoIDPLbUR0rk59kEkPU17itdrVWA/kLMt3w+w==' ~/Desktop/rockyou.txt
```

## What it does

- Decodes the Mirth Connect base64 hash
- Extracts salt and hash components
- Converts them to Hashcat format: `sha256:600000:<salt>:<hash>`
- Runs Hashcat with mode `10900` (PBKDF2-HMAC-SHA256)
