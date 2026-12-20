FROM alpine:3.22

RUN apk add --no-cache \
    iproute2 \
    iptables \
    iputils \
    tcpdump \
    iperf3 \
    traceroute \
    bash \
    keepalived

COPY routers/entrypoint.sh /usr/local/bin/router-entrypoint

RUN chmod +x /usr/local/bin/router-entrypoint

CMD ["sleep", "infinity"]
