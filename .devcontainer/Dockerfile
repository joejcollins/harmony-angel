# Container image
# ===============
# Everything is based on Resolute Racoon, since this is an LTS distro.

FROM mcr.microsoft.com/devcontainers/base:resolute

# Often UV is installed using parts copied from the UV docker image, but this
# approach is more reliable for different base images.
RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
 && cp /root/.local/bin/uv /usr/local/bin/uv

# Fixed uv cache to improve the venv build time
RUN mkdir -p /opt/uv-cache
ENV UV_CACHE_DIR=/opt/uv-cache \
    UV_LINK_MODE=copy
WORKDIR /app
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-install-project \
 && uv cache prune --ci
RUN chmod -R 777 /opt/uv-cache

# Add some labels so it looks nice in Github packages.
LABEL org.opencontainers.image.source=https://github.com/earthroverprogram/harmony-angel/
LABEL org.opencontainers.image.description="harmony-angel development container."