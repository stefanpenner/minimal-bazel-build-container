# Use a modern base image
FROM ubuntu:24.04

# Avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies
RUN apt-get update && apt-get install -y \
    curl \
    git \
    build-essential \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Install Bazelisk
RUN BAZELISK_ARCH=$(dpkg --print-architecture) && \
    curl -L "https://github.com/bazelbuild/bazelisk/releases/download/v1.25.0/bazelisk-linux-$BAZELISK_ARCH" -o /usr/local/bin/bazel \
    && chmod +x /usr/local/bin/bazel

# Create a non-root user and setup cache directory
RUN useradd -m builder && \
    mkdir -p /home/builder/.cache && \
    chown -R builder:builder /home/builder/.cache

USER builder
WORKDIR /home/builder/workspace

# Copy the workspace (optional, but good for a standalone build container)
# For iteration, we might want to mount the volume instead.
# For now, let's just make it ready.

ENTRYPOINT ["bazel"]
CMD ["test", "//..."]
