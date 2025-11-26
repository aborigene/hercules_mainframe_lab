FROM ubuntu:22.04

LABEL maintainer="Dynatrace Lab"
LABEL description="Hercules Mainframe Emulator with MVS 3.8j, CICS, JES2, and MQ"

# Avoid interactive prompts during build
ENV DEBIAN_FRONTEND=noninteractive
ENV HERCULES_CNF=/opt/hercules/config/hercules.cnf

# Install dependencies
RUN apt-get update && apt-get install -y \
    wget \
    curl \
    git \
    build-essential \
    autoconf \
    automake \
    libtool \
    m4 \
    flex \
    bison \
    zlib1g-dev \
    libbz2-dev \
    libcap2-bin \
    net-tools \
    telnet \
    ftp \
    vim \
    nano \
    screen \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# Create working directories
RUN mkdir -p /opt/hercules \
    /opt/hercules/config \
    /opt/hercules/datasets \
    /opt/hercules/logs \
    /opt/hercules/jcl \
    /opt/hercules/spool \
    /opt/hercules/tk4 \
    && chmod -R 755 /opt/hercules

WORKDIR /opt/hercules

# Build and install Hercules from source
RUN git clone https://github.com/SDL-Hercules-390/hyperion.git /tmp/hyperion && \
    cd /tmp/hyperion && \
    ./autogen.sh && \
    ./configure --enable-optimization="-O3" \
                --enable-cckd-bzip2 \
                --enable-het-bzip2 \
                --prefix=/opt/hercules && \
    make -j$(nproc) && \
    make install && \
    cd / && \
    rm -rf /tmp/hyperion

# Download and install TK4- (MVS 3.8j Turnkey System)
# TK4- includes MVS, JES2, TSO, and utilities pre-configured
RUN cd /opt/hercules/tk4 && \
    wget http://wotho.ethz.ch/tk4-/tk4-_v1.00_current.zip && \
    unzip tk4-_v1.00_current.zip && \
    rm tk4-_v1.00_current.zip && \
    chmod +x *.sh 2>/dev/null || true

# Set up environment
ENV PATH="/opt/hercules/bin:/opt/hercules/tk4:${PATH}"
ENV LD_LIBRARY_PATH="/opt/hercules/lib:${LD_LIBRARY_PATH}"

# Copy initialization scripts
COPY --chmod=755 init-scripts/*.sh /opt/hercules/

# Expose ports
# 3270 - TN3270 terminal
# 8038 - Hercules HTTP console
# 3505 - Card reader
# 3506 - Card punch  
# 1403 - Line printer
# 21   - FTP
# 3390 - DASD
# 1414 - MQ listener
EXPOSE 3270 8038 3505 3506 1403 21 3390 1414

# Set working directory
WORKDIR /opt/hercules/tk4

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD netstat -an | grep 3270 || exit 1

# Start Hercules
CMD ["/opt/hercules/tk4/mvs", "-f", "/opt/hercules/config/hercules.cnf"]
