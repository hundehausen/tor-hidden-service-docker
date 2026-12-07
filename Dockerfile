# Pinned by digest for reproducible builds. Dependabot bumps the digest.
# To refresh manually:
#   docker buildx imagetools inspect alpine:3.24 --format '{{.Manifest.Digest}}'
FROM alpine:3.25@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc

LABEL maintainer="hundehausen"
LABEL description="Tor Hidden Service Docker Image"

# Packages are pinned so rebuilds resolve the same bytes. Alpine keeps only the
# newest revision per branch, so when a pinned package disappears from v3.24,
# bump it here and rebuild: https://pkgs.alpinelinux.org/packages?branch=v3.24
ENV TOR_VERSION=0.4.9.18-r0

# Install packages & Create directory
RUN apk add --no-cache \
    tor=${TOR_VERSION} \
    && chown -R tor:tor /var/lib/tor/ \
    && chmod -R 700 /var/lib/tor/ \
    && rm -rf /var/cache/apk/*

# Copy configuration files and scripts
COPY torrc /etc/tor/torrc
COPY --chown=tor:tor entrypoint.sh /entrypoint.sh

# Make the entrypoint script executable
RUN chmod +x /entrypoint.sh

# tor-resolve uses the same SOCKS proxy and needs no curl/TLS stack
HEALTHCHECK --interval=300s --timeout=3s \
CMD tor-resolve -4 check.torproject.org 127.0.0.1:9050 >/dev/null

# Expose the Tor SOCKS port
EXPOSE 9050

# Run as the unprivileged tor user (uid 100, gid 101)
USER tor

# Set the entrypoint
ENTRYPOINT ["/entrypoint.sh"]

# Default command
CMD ["tor"]
