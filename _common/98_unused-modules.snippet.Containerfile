# Block kernel modules that none of the hats need, see the conf file for details.
# Before installing it, the build log lists every listed module that is built
# into this kernel (the block does nothing) or that is not shipped at all.
RUN \
    --mount=type=bind,source=./_common/98_unused-modules,target=/tmp/98_unused-modules \
    set -eu; \
    kver="$(rpm -q kernel | cut -d- -f2-)"; \
    for m in $(awk '$1 == "install" { print $2 }' /tmp/98_unused-modules/hatter-unused-modules.conf); do \
        f="$(modinfo -k "$kver" -F filename "$m" 2>/dev/null || true)"; \
        case "$f" in \
            "") echo "unused-modules: $m is not shipped with $kver" ;; \
            "(builtin)") echo "unused-modules: WARNING $m is built into $kver, blocking it has no effect" ;; \
        esac; \
    done; \
    install -Dm644 /tmp/98_unused-modules/hatter-unused-modules.conf \
        /usr/lib/modprobe.d/50-hatter-unused-modules.conf

# Only CAP_SYS_MODULE may autoload tty line disciplines (n_gsm, n_hdlc, slip, ...)
RUN echo "dev.tty.ldisc_autoload = 0" > /usr/lib/sysctl.d/50-hatter-ldisc-autoload.conf
