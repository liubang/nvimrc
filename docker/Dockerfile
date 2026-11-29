# Copyright (c) 2024 The Authors. All rights reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# Authors: liubang (it.liubang@gmail.com)

ARG NVIM_VERSION=0.12.6

FROM --platform=$TARGETPLATFORM ubuntu:24.04 AS neovim
ARG TARGETARCH
ARG NVIM_VERSION

RUN apt-get update && \
    apt-get install --no-install-recommends -y ca-certificates curl && \
    case "$TARGETARCH" in \
      amd64) nvim_arch=x86_64; checksum=474430d53e6264f6d6dd18db42d6dc9df3a1b56ca9e88a325bbf860e1a811d87 ;; \
      arm64) nvim_arch=arm64; checksum=8f1f64a0bdb97247034038c3823c6cbad5bdf9ecd5751b85494b71c3ee04c815 ;; \
      *) echo "Unsupported architecture: $TARGETARCH" >&2; exit 1 ;; \
    esac && \
    curl -fsSL "https://github.com/neovim/neovim/releases/download/v${NVIM_VERSION}/nvim-linux-${nvim_arch}.tar.gz" -o /tmp/nvim.tar.gz && \
    echo "${checksum}  /tmp/nvim.tar.gz" | sha256sum -c - && \
    mkdir -p /opt/app && \
    tar -xzf /tmp/nvim.tar.gz -C /opt/app && \
    mv "/opt/app/nvim-linux-${nvim_arch}" /opt/app/nvim && \
    rm -rf /tmp/nvim.tar.gz /var/lib/apt/lists/*

FROM --platform=$TARGETPLATFORM ubuntu:24.04

ARG BUILDARCH

RUN apt update &&                          \
    apt install --no-install-recommends -y \
    curl                                   \
    git                                    \
    npm                                    \
    python3                                \
    python3-pip                            \
    python3-venv                           \
    autoconf                               \
    automake                               \
    make                                   \
    cmake                                  \
    gcc                                    \
    g++                                    \
    pkg-config                             \
    unzip                                  \
    lua5.3                                 \
    nodejs                                 \
    ripgrep                                \
    golang-go &&                           \
    apt clean &&                           \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/app
COPY --from=neovim /opt/app/nvim /opt/app/nvim

ENV HOME=/home/neovim

RUN groupdel users                                              \
  && groupadd -r neovim                                         \
  && useradd --create-home --home-dir $HOME                     \
             -r -g neovim                                       \
             neovim

COPY --chown=neovim:neovim . "${HOME}/.config/nvim/"

USER neovim
ENV PYTHON3_HOST_PROG="${HOME}/.venv/bin/python"
ENV PATH=/opt/app/nvim/bin:$PATH

RUN mkdir -p $HOME/workspace &&             \
    python3 -m venv $HOME/.venv &&          \
    $PYTHON3_HOST_PROG -m pip install --no-cache-dir pynvim && \
    go env -w GO111MODULE=on &&             \
    go env -w GOPATH=$HOME/.go &&                    \
    nvim --headless +'Lazy! sync'                     \
      "+lua local ok, err = pcall(function() assert(not require('lazy.manage.checker').has_errors(), 'plugin synchronization failed') end); if not ok then vim.api.nvim_err_writeln(err); vim.cmd('cquit') end" \
      +qa

WORKDIR $HOME/workspace

ENTRYPOINT ["/bin/bash", "-c", "nvim"]
