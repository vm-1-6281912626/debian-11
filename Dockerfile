FROM debian:12

ENV DEBIAN_FRONTEND=noninteractive
ENV NVM_DIR=/root/.nvm

RUN apt update && \
    apt install -y \
    nano \
    wget \
    curl \
    gnupg \
    ca-certificates \
    git \
    dropbear \
    openssh-sftp-server \
    passwd && \
    apt clean

RUN echo "root:root6767" | chpasswd

# Install NVM
RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.6/install.sh | bash

# Install Node.js 24 and PM2, then symlink the version dir (not the bin dir)
RUN . "$NVM_DIR/nvm.sh" && \
    nvm install 24 && \
    nvm alias default 24 && \
    npm install -g pm2 && \
    ln -sfn "$(dirname "$(dirname "$(nvm which default)")")" "$NVM_DIR/versions/node/current"

ENV PATH="$NVM_DIR/versions/node/current/bin:$PATH"

# Source nvm.sh at runtime as a safety net so pm2 always resolves
CMD ["bash", "-c", ". $NVM_DIR/nvm.sh && pm2 start $(which dropbear) --name sshd -- -F && pm2 logs"]
