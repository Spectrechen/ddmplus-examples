#!/bin/sh
# Prints how many full days the certificate named $4 in the System keychain is still valid (negative: expired).
# With several certificates of that name, the one that lasts longest counts. Reads certificates only, never keys.
set -eu
name="$4"
pem=$(/usr/bin/security find-certificate -a -c "$name" -p /Library/Keychains/System.keychain)
[ -n "$pem" ] || { echo "<result>missing</result>"; exit 0; }

now=$(/bin/date +%s)
best=""
cert=""
while IFS= read -r line; do
  cert="$cert$line
"
  case "$line" in *"END CERTIFICATE"*) ;; *) continue ;; esac
  # notAfter=Jan 10 12:00:00 2027 GMT
  end=$(printf '%s' "$cert" | /usr/bin/openssl x509 -noout -enddate | /usr/bin/cut -d= -f2)
  end=$(LC_ALL=C /bin/date -j -u -f "%b %d %T %Y %Z" "$end" +%s)
  days=$(( (end - now) / 86400 ))
  if [ -z "$best" ] || [ "$days" -gt "$best" ]; then best=$days; fi
  cert=""
done <<PEM
$pem
PEM
echo "<result>$best</result>"
