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

ARG NVIM_VERSION=0.13.0

FROM --platform=$TARGETPLATFORM ubuntu:24.04 AS neovim
ARG TARGETARCH
ARG NVIM_VERSION

RUN apt-get update && \
    apt-get install --no-install-recommends -y ca-certificates curl && \
    case "$TARGETARCH" in \
      amd64) nvim_arch=x86_64; checksum=c5729f72f4e1928b5a986237f6b9e0751471724734389c3d6110dab857a805a0 ;; \
      arm64) nvim_arch=arm64; checksum=2b7008f7f7dbf794b5d9e9a21422d629b4e46df98954b67eca1e0700c21f98b8 ;; \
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
    fd-find                                \
    nodejs                                 \
    ripgrep                                \
    golang-go &&                           \
    ln -sf /usr/bin/fdfind /usr/local/bin/fd && \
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
ENV PATH=/opt/app/nvim/bin:$PATH

RUN mkdir -p $HOME/workspace &&             \
    go env -w GO111MODULE=on &&             \
    go env -w GOPATH=$HOME/.go &&                    \
    nvim --headless +'Lazy! sync'                     \
      "+lua local ok, err = pcall(function() assert(not require('lazy.manage.checker').has_errors(), 'plugin synchronization failed') end); if not ok then vim.api.nvim_err_writeln(err); vim.cmd('cquit') end" \
      +qa

WORKDIR $HOME/workspace

ENTRYPOINT ["/bin/bash", "-c", "nvim"]
