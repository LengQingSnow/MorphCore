FROM morphcore-rtlscout:local
USER root
RUN sed -i 's|http://|https://|g' /etc/apt/sources.list.d/ubuntu.sources && \
    apt-get update && \
    apt-get install -y --no-install-recommends gcc-riscv64-unknown-elf binutils-riscv64-unknown-elf libelf-dev srecord && \
    rm -rf /var/lib/apt/lists/*
RUN uv venv --python /usr/bin/python3 /opt/ibex-venv && \
    uv pip install --python /opt/ibex-venv/bin/python 'fusesoc==2.4.3' pyyaml mako hjson packaging
ENV PATH="/opt/ibex-venv/bin:${PATH}"
WORKDIR /work
ENTRYPOINT []
