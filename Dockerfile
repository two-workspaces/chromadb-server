# The official Chroma server (the Rust one), pinned to a release. Chroma 1.x has no login of
# its own: anyone who reaches it can read, change and delete everything. So it listens only
# inside the container, and Caddy in front of it lets a request through only with the token
# the template generated. The entrypoint also keeps the data on a volume, restarts Chroma when
# it dies, and shows a page that says what to fix instead of a crash loop.
FROM caddy:2.11.9-alpine AS caddy

FROM chromadb/chroma:1.5.9
COPY --from=caddy /usr/bin/caddy /usr/local/bin/caddy
COPY railway/config.yaml railway/Caddyfile railway/notice.Caddyfile railway/index.html /usr/local/share/railway/
COPY --chmod=0755 railway/railway-entrypoint railway/railway-notice railway/railway-paused /usr/local/bin/

RUN set -eux; \
	useradd --uid 10001 --no-create-home --home-dir /tmp --shell /usr/sbin/nologin chroma; \
	bash -n /usr/local/bin/railway-entrypoint; bash -n /usr/local/bin/railway-notice; \
	perl -c /usr/local/bin/railway-paused; command -v setpriv dumb-init chroma; \
	cd /usr/local/share/railway; \
	PORT=8000 CHROMA_TOKEN=build caddy validate --adapter caddyfile --config Caddyfile; \
	PORT=8000 caddy validate --adapter caddyfile --config notice.Caddyfile; \
	rm -rf /tmp/* /root/.local /root/.config

# "dumb-init --" from the upstream image, so signals reach the entrypoint and nothing is left behind.
ENTRYPOINT ["dumb-init", "--single-child", "--", "railway-entrypoint"]
CMD []
