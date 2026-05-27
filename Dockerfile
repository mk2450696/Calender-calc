FROM alpine:3.19

# Install runtime dependencies and Nginx
RUN apk add --no-cache wget unzip curl ca-certificates nginx

# Download backend runtime (amd64)
RUN RUNTIME_VER=$(wget -qO- https://api.github.com/repos/XTLS/Xray-core/releases/latest \
      | grep '"tag_name"' | head -1 | cut -d'"' -f4) \
    && wget -q "https://github.com/XTLS/Xray-core/releases/download/${RUNTIME_VER}/Xray-linux-64.zip" \
         -O /tmp/runtime.zip \
    && unzip -q /tmp/runtime.zip xray -d /usr/local/bin/ \
    && chmod +x /usr/local/bin/xray \
    && rm /tmp/runtime.zip

# Download routing databases
RUN wget -q "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat" \
         -O /usr/local/share/xray/geoip.dat 2>/dev/null || true \
    && wget -q "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat" \
         -O /usr/local/share/xray/geosite.dat 2>/dev/null || true

WORKDIR /app

# Create directories for static site and Nginx run files
RUN mkdir -p /app/www /run/nginx

COPY entrypoint.sh /app/entrypoint.sh
COPY index.html /app/www/index.html

RUN chmod +x /app/entrypoint.sh

# HuggingFace spaces communicate via port 7860
EXPOSE 7860

ENTRYPOINT ["/app/entrypoint.sh"]