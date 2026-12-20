# FPGA development environment for the iCEBreaker (iCE40UP5K)
#
# Same toolchain as the UCSC CSE 125/225 course container (ucsclearn/cse-x25),
# rebuilt on plain Ubuntu so it runs natively on Apple Silicon and keeps the
# tool names/paths the course Makefiles expect (YOSYS ?= /usr/bin/yosys, etc.)

FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=America/Los_Angeles \
    LANG=C.UTF-8

# iverilog, verilator -> simulation + lint
# yosys               -> synthesis (/usr/bin/yosys)
# nextpnr-ice40       -> place and route for the UP5K
# fpga-icestorm       -> icepack, icetime, iceprog
# nodejs/npm, librsvg2-bin, graphviz -> netlistsvg schematic PDFs
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        git \
        make \
        sudo \
        python3 \
        python3-dev \
        python3-venv \
        iverilog \
        verilator \
        yosys \
        nextpnr-ice40 \
        fpga-icestorm \
        nodejs \
        npm \
        librsvg2-bin \
        graphviz \
    && rm -rf /var/lib/apt/lists/*

RUN npm install -g netlistsvg

# Python venv on PATH (Ubuntu 24.04 blocks system-wide pip).
# cocotb pinned to 1.9.2 to match the course utilities and ML-Audio.
COPY requirements.txt /tmp/requirements.txt
ENV VIRTUAL_ENV=/opt/venv \
    PATH=/opt/venv/bin:$PATH
RUN python3 -m venv /opt/venv \
    && pip install --no-cache-dir --upgrade pip setuptools wheel \
    && pip install --no-cache-dir -r /tmp/requirements.txt \
    && rm /tmp/requirements.txt

# Non-root user "fpga" (same as the course container).
# Ubuntu 24.04 ships a default "ubuntu" user with UID 1000, so remove it first.
RUN userdel -r ubuntu 2>/dev/null || true \
    && useradd -m -s /bin/bash -u 1000 fpga \
    && echo "fpga ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/fpga \
    && chmod 0440 /etc/sudoers.d/fpga \
    && chown -R fpga:fpga /opt/venv

USER fpga
WORKDIR /home/fpga
CMD ["/bin/bash"]
