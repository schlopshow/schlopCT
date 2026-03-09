# ============================================================
# Base Arch Linux Image
# ============================================================

FROM archlinux:base-devel

# ── Pacman config ────────────────────────────────────────────
RUN sed -i 's/#Color/Color/'                            /etc/pacman.conf && \
    sed -i 's/#ParallelDownloads = 5/ParallelDownloads = 5/' /etc/pacman.conf

# ── System update + base packages ───────────────────────────
RUN pacman -Syu --noconfirm && \
    pacman -S --noconfirm --needed \
        base \
        base-devel \
        bash \
        zsh \
        git \
        curl \
        wget \
        sudo \
        ca-certificates \
        which \
        less \
        man-db \
        vim \
        neovim \
        fzf \
        jq \
        tree \
        htop \
        openssh \
        rsync \
        unzip \
        bc \
    && pacman -Scc --noconfirm

# ── Locale & timezone ────────────────────────────────────────
RUN echo "en_US.UTF-8 UTF-8" >> /etc/locale.gen && \
    locale-gen && \
    echo "LANG=en_US.UTF-8" > /etc/locale.conf

ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8
ENV TZ=UTC

# ── Non-root builder user (required for yay / AUR) ──────────
RUN useradd -m -G wheel -s /bin/zsh builder && \
    echo "%wheel ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers

# ── Install yay ──────────────────────────────────────────────
USER builder
WORKDIR /home/builder

RUN git clone https://aur.archlinux.org/yay.git /tmp/yay && \
    cd /tmp/yay && \
    makepkg -si --noconfirm && \
    rm -rf /tmp/yay

# ── Back to root for runtime ─────────────────────────────────
USER root
WORKDIR /root

CMD ["/bin/bash"]
