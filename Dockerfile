# syntax=docker/dockerfile:1
FROM ubuntu:26.04

# Public keys that are authorized for SSH access, one per line
ENV SSH_KEY=""

# Applications like Java otherwise encode their output as ASCII. This applies to docker exec sessions,
# SSH sessions get it from /etc/default/locale
ENV LANG=C.UTF-8

EXPOSE 22

RUN apt-get update && \
  DEBIAN_FRONTEND=noninteractive \
  apt-get install --no-install-recommends -y \
    ca-certificates \
    curl \
    wget \
    git \
    sudo \
    openssh-server \
    bash-completion \
    tar \
    xz-utils \
    zip \
    unzip \
    libatomic1 \
    less \
    nano \
    vim \
    procps \
    iproute2 \
    iputils-ping \
    dnsutils && \
  rm -rf /var/lib/apt/lists/* /var/tmp/* /tmp/*

# A non-locked password entry is required for key logins
RUN usermod -p '*' ubuntu

COPY /root /

# The agents are installed outside the home directory, so that the persistent home only contains their configuration.
# The installers require sudo, which is removed afterward together with all setuid and setgid bits
RUN install -d -o ubuntu -g ubuntu /opt/agents && \
  echo "ubuntu ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/agents-install && \
  chmod 0440 /etc/sudoers.d/agents-install && \
  runuser -u ubuntu -- env HOME=/opt/agents /defaults/agents_install.sh && \
  rm -f /etc/sudoers.d/agents-install && \
  SUDO_FORCE_REMOVE=yes DEBIAN_FRONTEND=noninteractive apt-get purge -y sudo && \
  find / -xdev -type f \( -perm -4000 -o -perm -2000 \) -exec chmod u-s,g-s {} + && \
  rm -rf /var/lib/apt/lists/* /var/tmp/* /tmp/*

VOLUME /home/ubuntu

ENTRYPOINT ["/defaults/entrypoint.sh"]
