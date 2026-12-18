RUN \
    --mount=type=cache,dst=/var/cache/dnf \
    --mount=type=cache,dst=/var/cache/libdnf5 \
	dnf install -y \
        perl-Config-IniFiles perl-Data-Dumper perl-Capture-Tiny perl-Getopt-Long lzop mbuffer mhash pv

# Sanoid v2.3.0, following
# https://github.com/jimsalterjrs/sanoid/blob/master/INSTALL.md#rhelcentosalmalinux
RUN \
    set -eu; \
    mkdir -p /tmp/sanoid; \
    curl -fsSL -o /tmp/sanoid.tar.gz https://github.com/jimsalterjrs/sanoid/archive/refs/tags/v2.3.0.tar.gz; \
    echo "1d8735a271a34ec87ea46313a66f6f20bd38b583886924574d3c1f72ea173620  /tmp/sanoid.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/sanoid.tar.gz -C /tmp/sanoid --strip-components=1; \
    install -m755 -t /usr/sbin \
        /tmp/sanoid/sanoid /tmp/sanoid/syncoid /tmp/sanoid/findoid /tmp/sanoid/sleepymutex; \
    install -d /etc/sanoid; \
    install -m644 /tmp/sanoid/sanoid.defaults.conf /etc/sanoid/sanoid.defaults.conf; \
    install -m644 /tmp/sanoid/sanoid.conf /etc/sanoid/sanoid.example.conf; \
    touch /etc/sanoid/sanoid.conf; \
    rm -rf /tmp/sanoid /tmp/sanoid.tar.gz

RUN \
    --mount=type=bind,source=./_common/02_sanoid,target=/tmp/02_sanoid \
    install -m644 -t /usr/lib/systemd/system \
        /tmp/02_sanoid/sanoid.service \
        /tmp/02_sanoid/sanoid-prune.service \
        /tmp/02_sanoid/sanoid.timer \
    && systemctl enable sanoid-prune.service sanoid.timer
