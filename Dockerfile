FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1 DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
 && apt-get install -y --no-install-recommends ttyd curl ca-certificates git bash procps \
 && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
 && apt-get install -y --no-install-recommends nodejs \
 && rm -rf /var/lib/apt/lists/*
RUN pip install --no-cache-dir "reverse-api-engineer==0.18.0"
RUN npm install -g @opencode/cli && opencode --version || true
RUN mkdir -p /etc/midad && cat > /etc/midad/banner.txt <<'BAN'
==============================================
  محطة الأدوات — reverse-api-engineer
==============================================
  للتشغيل:            reverse-api-engineer
  فحص سريع بلا متصفح:  reverse-api-engineer agent --dry-run -p "test" -u "https://example.com"
  قائمة التشغيلات:     reverse-api-engineer list --json
  الموديل المجاني:     /model ثم اختر opencode/big-pickle
  ملاحظة: النسخة المجانية بلا متصفح، فلا تستطيع زيارة موقع جديد.
==============================================
BAN
RUN cat > /usr/local/bin/entrypoint.sh <<'EP'
#!/bin/bash
set -e
if [ -z "${TTYD_USER:-}" ] || [ -z "${TTYD_PASS:-}" ]; then
  echo "TTYD_USER and TTYD_PASS must be set" >&2
  exit 1
fi
PORT="${PORT:-8080}"
exec ttyd --port "$PORT" --interface 0.0.0.0 \
  --credential "${TTYD_USER}:${TTYD_PASS}" --writable \
  bash -lc 'cat /etc/midad/banner.txt; exec bash -l'
EP
RUN chmod +x /usr/local/bin/entrypoint.sh
WORKDIR /root
EXPOSE 8080
CMD ["/usr/local/bin/entrypoint.sh"]
