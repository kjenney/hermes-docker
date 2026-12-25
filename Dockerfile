FROM nousresearch/hermes-agent

# Upgrading packaging and installing useful tools - starting with github-cli
RUN mkdir -p -m 755 /etc/apt/keyrings \
    && out=$(mktemp) && wget -nv -O$out https://cli.github.com/packages/githubcli-archive-keyring.gpg \
	&& cat $out | tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null \
	&& chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
	&& mkdir -p -m 755 /etc/apt/sources.list.d \
	&& echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
	&& apt update \
    && apt upgrade -y \
    && apt install -y \
    gh \
    ca-certificates \
    chromium \
    curl \
    dnsutils \
    ffmpeg \
    vim \
    wget \
    fonts-liberation \
    fonts-noto-cjk \
    fonts-noto-color-emoji \
    && apt clean

# Tailscale client/daemon binaries (static tarball from pkgs.tailscale.com;
# the official apt repo is no longer served). The client is used by the
# container to talk to the tailscaled sidecar in docker-compose.yml.
RUN curl -fsSL https://pkgs.tailscale.com/stable/tailscale_latest_amd64.tgz -o /tmp/ts.tgz \
    && tar -xzf /tmp/ts.tgz -C /tmp \
    && install -m 0755 /tmp/tailscale_*/tailscale /usr/local/bin/tailscale \
    && install -m 0755 /tmp/tailscale_*/tailscaled /usr/local/bin/tailscaled \
    && rm -rf /tmp/ts.tgz /tmp/tailscale_* \
