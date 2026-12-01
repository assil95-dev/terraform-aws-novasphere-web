#!/bin/bash
set -euo pipefail

dnf install -y httpd

SECRET_PATH="/${project}/${environment}/app_secret"
SECRET_FILE="/etc/${project}-secret"
STATUS="non"

# le paramètre peut arriver en retard, on réessaie
for i in 1 2 3 4 5 6; do
  if VALUE=$(aws ssm get-parameter --name "$SECRET_PATH" --with-decryption \
       --region "${region}" --query 'Parameter.Value' --output text 2>/dev/null); then
    install -m 600 /dev/null "$SECRET_FILE"
    printf '%s' "$VALUE" > "$SECRET_FILE"
    STATUS="oui"
    break
  fi
  sleep 10
done
# surtout ne jamais afficher la valeur
unset VALUE

TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
IID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  "http://169.254.169.254/latest/meta-data/instance-id")

cat > /var/www/html/index.html <<HTML
<!doctype html>
<html lang="fr">
<head><meta charset="utf-8"><title>${project} - ${environment}</title></head>
<body>
  <h1>${project}</h1>
  <p>Environnement : <strong>${environment}</strong></p>
  <p>Version : v1.1.0</p>
  <p>Instance : $IID</p>
  <p>secret chargé : $STATUS</p>
</body>
</html>
HTML

systemctl enable --now httpd-
