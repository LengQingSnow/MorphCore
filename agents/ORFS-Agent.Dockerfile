ARG ORFS_BASE=openroad/orfs:latest
FROM ${ORFS_BASE}

RUN apt-get update \
    && apt-get install -y --no-install-recommends bc python3-venv \
    && rm -rf /var/lib/apt/lists/* \
    && python3 -m venv /opt/morphcore-orfs-agent \
    && /opt/morphcore-orfs-agent/bin/python -m pip install --no-cache-dir --timeout 45 \
       --index-url https://mirrors.aliyun.com/pypi/simple/ \
       numpy pandas scikit-learn scipy anthropic openai google-auth requests pyyaml python-dotenv scikit-optimize \
    && /opt/morphcore-orfs-agent/bin/python -m pip check

ENV PATH="/opt/morphcore-orfs-agent/bin:${PATH}"
