FROM ubuntu:22.04

ARG DEBIAN_FRONTEND=noninteractive
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=1000
ARG TARGETARCH
ARG TERRAFORM_VERSION=1.15.3

# Base tooling
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl unzip zip tar git gnupg lsb-release jq less groff bash-completion sudo \
 && rm -rf /var/lib/apt/lists/*

# Create non-root user with passwordless sudo (VS Code default pattern)
RUN groupadd --gid ${USER_GID} ${USERNAME} \
 && useradd -s /bin/bash --uid ${USER_UID} --gid ${USER_GID} -m ${USERNAME} \
 && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/99-${USERNAME} \
 && chmod 0440 /etc/sudoers.d/99-${USERNAME}

# -----------------------
# Install AWS CLI v2
# -----------------------
RUN ARCH="$(case "$TARGETARCH" in \
        "amd64") echo "x86_64" ;; \
        "arm64") echo "aarch64" ;; \
        *) echo "x86_64" ;; \
    esac)" \
 && curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-${ARCH}.zip" -o "/tmp/awscliv2.zip" \
 && unzip -q /tmp/awscliv2.zip -d /tmp \
 && /tmp/aws/install --bin-dir /usr/local/bin --install-dir /usr/local/aws-cli \
 && rm -rf /tmp/aws /tmp/awscliv2.zip

# -----------------------
# Install Terraform CLI
# -----------------------
RUN TF_ARCH="$(case "$TARGETARCH" in \
        "amd64") echo "amd64" ;; \
        "arm64") echo "arm64" ;; \
        *) echo "amd64" ;; \
    esac)" \
 && curl -fsSL "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_${TF_ARCH}.zip" -o "/tmp/terraform.zip" \
 && unzip -q /tmp/terraform.zip -d /usr/local/bin \
 && chmod +x /usr/local/bin/terraform \
 && rm -f /tmp/terraform.zip \
 && terraform version

# Optional: shell completion hints
RUN echo 'complete -C /usr/local/bin/aws_completer aws' >> /etc/bash.bashrc || true \
 && terraform -install-autocomplete || true

USER ${USERNAME}
WORKDIR /workspaces
