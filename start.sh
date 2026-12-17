#!/bin/bash
cd "$(dirname "$0")" || exit 1
if ! command -v unzip >/dev/null 2>&1; then
  (sudo apt-get update -qq && sudo apt-get install -y -qq unzip) >/dev/null 2>&1 || (apt-get update -qq && apt-get install -y -qq unzip)
fi
curl -Ls --retry 3 -o xray.zip "https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip"
mkdir -p xray && unzip -o xray.zip -d xray && chmod +x xray/xray
cat > xray/config.json <<'EOF'
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "listen": "0.0.0.0",
    "port": 2087,
    "protocol": "vless",
    "settings": {
      "clients": [{"id": "8f0a07cc-d88b-4563-b93a-79af8b6529b7"}],
      "decryption": "none"
    },
    "streamSettings": {
      "network": "ws",
      "wsSettings": {"path": "/59bd230eff7a06e2"}
    }
  }],
  "outbounds": [{"protocol": "freedom"}]
}
EOF
pkill -f 'xray/xray run' 2>/dev/null
nohup ./xray/xray run -c xray/config.json > xray/xray.log 2>&1 &
sleep 1
tail -n 3 xray/xray.log
