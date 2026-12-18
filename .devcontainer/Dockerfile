# Use the official Microsoft Dev Container base image for Debian Trixie.
# Trixie includes tex-fmt which is convenient for LaTeX development.
FROM mcr.microsoft.com/devcontainers/base:trixie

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

# Install LaTeX.
RUN apt --quiet update \
    && apt install --assume-yes \
    latexmk \
    pandoc \
    tex-fmt \
    texlive-extra-utils \
    texlive-latex-extra \
    texlive-science \
    && apt clean \
    && rm -rf /var/lib/apt/lists/*

# Add some labels so it looks nice in Github packages.
LABEL org.opencontainers.image.source=https://github.com/earthroverprogram/harmony-angel/
LABEL org.opencontainers.image.description="harmony-angel development container."
