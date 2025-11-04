FROM ubuntu:22.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1
ENV PIP_NO_CACHE_DIR=1
ENV PIP_DISABLE_PIP_VERSION_CHECK=1

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        python3.10 \
        python3.10-venv \
        python3-pip \
        gcc \
        g++ \
        libc6-dev \
        libssl-dev \
        libffi-dev \
        python3-dev && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

COPY requirements.txt /tmp/requirements.txt
RUN pip install --upgrade pip setuptools wheel && \
    pip install --no-cache-dir -r /tmp/requirements.txt


FROM ubuntu:22.04

LABEL org.opencontainers.image.title="HSM API Service"
LABEL org.opencontainers.image.description="Production-ready HSM API with SoftHSM"
LABEL org.opencontainers.image.vendor="RDO Beheer"
LABEL org.opencontainers.image.version="0.2.3"

ARG USER_ID=1000
ARG GROUP_ID=1000
ARG EASYRSA_VERSION=3.1.5

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1
ENV PATH="/opt/venv/bin:$PATH"
ENV EASYRSA_VERSION=${EASYRSA_VERSION}
ENV EASYRSA_PKI=/src/secrets/pki

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        python3.10 \
        python3.10-venv \
        ca-certificates \
        softhsm \
        opensc \
        openssl \
        wget \
        supervisor \
        nginx \
        sudo \
        curl && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

RUN groupadd --gid ${GROUP_ID} hsmuser && \
    useradd --uid ${USER_ID} --gid ${GROUP_ID} --shell /bin/bash --create-home hsmuser && \
    usermod -aG sudo hsmuser && \
    echo '%sudo ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

WORKDIR /tmp
RUN wget -q https://github.com/OpenVPN/easy-rsa/releases/download/v${EASYRSA_VERSION}/EasyRSA-${EASYRSA_VERSION}.tgz && \
    tar xzf EasyRSA-${EASYRSA_VERSION}.tgz && \
    mv EasyRSA-${EASYRSA_VERSION} /usr/local/bin/ && \
    ln -s /usr/local/bin/EasyRSA-${EASYRSA_VERSION}/easyrsa /usr/local/bin/easyrsa && \
    rm -rf /tmp/*

COPY --from=builder /opt/venv /opt/venv

WORKDIR /src

COPY --chown=hsmuser:hsmuser app ./app
COPY --chown=hsmuser:hsmuser docker/nginx ./nginx
COPY --chown=hsmuser:hsmuser docker/hsm-conf.yml ./conf.yml
COPY --chown=hsmuser:hsmuser docker/logging.conf ./logging.conf
COPY --chown=hsmuser:hsmuser docker/hypercorn-config.toml ./hypercorn-config.toml

COPY --chown=root:root docker/start-container.sh /usr/local/bin/start-container.sh
COPY --chown=root:root docker/init-easyrsa.sh /usr/local/bin/init-easyrsa.sh
COPY --chown=root:root docker/init-softhsm.sh /usr/local/bin/init-softhsm.sh
COPY --chown=root:root docker/supervisord.conf /etc/supervisor/conf.d/supervisord.conf

RUN chmod +x /usr/local/bin/start-container.sh \
             /usr/local/bin/init-easyrsa.sh \
             /usr/local/bin/init-softhsm.sh

RUN mkdir -p /src/secrets /var/log/supervisor /var/log/nginx && \
    chown -R hsmuser:hsmuser /src/secrets /var/log/supervisor

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:8000/ || exit 1

ENTRYPOINT ["/usr/local/bin/start-container.sh"]
