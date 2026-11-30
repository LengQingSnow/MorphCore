FROM ghcr.io/huawei-csl/rtlscout@sha256:29f2b96ba214e0f3ad5b9e91840047b537f87e7630503bd3d245c3fc073b0759

WORKDIR /opt/morphcore-rtlscout
COPY pyproject.toml README.md LICENSE ./
COPY rtlscout ./rtlscout
COPY deps/spire-hdl ./deps/spire-hdl
RUN uv pip install --python /home/vscode/pyenv_eda/bin/python \
    --index-url https://mirrors.aliyun.com/pypi/simple/ ./deps/spire-hdl .
