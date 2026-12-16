# Sick
RUN echo "kernel.yama.ptrace_scope = 3" > /etc/sysctl.d/99-sick-ptrace-scope.conf

# Copyfail
RUN echo 'kargs = ["initcall_blacklist=algif_aead_init"]' > /usr/lib/bootc/kargs.d/02_copyfail.kargs.toml
RUN echo "install algif_aead /bin/false" > /etc/modprobe.d/copyfail.conf

# Dirtyfrag
RUN echo "install esp4 /bin/false" > /etc/modprobe.d/dirtyfrag.conf && \
    echo "install esp6 /bin/false" >> /etc/modprobe.d/dirtyfrag.conf && \
    echo "install rxrpc /bin/false" >> /etc/modprobe.d/dirtyfrag.conf

# Dirtywrap
RUN echo "install tls /bin/false" > /etc/modprobe.d/dirtywrap.conf
