FROM --platform=linux/amd64 ubuntu:22.04

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    build-essential cmake git wget python3 libssl-dev curl unzip ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /root
RUN git clone https://github.com/intel/linux-sgx.git && cd linux-sgx && \
    make preparation && \
    apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
      ocaml ocamlbuild automake autoconf libtool wget python-is-python3 \
      protobuf-compiler libprotobuf-dev libcurl4-openssl-dev libssl-dev \
      libxml2-dev libjsoncpp-dev && \
    make sdk && make sdk_install_pkg && \
    echo "yes" | linux/installer/bin/sgx_linux_x64_sdk_*_bin.bin && \
    echo 'source /opt/intel/sgxsdk/environment' >> /root/.bashrc

WORKDIR /workspace
COPY . /workspace
CMD ["/bin/bash", "-lc", "source /opt/intel/sgxsdk/environment && make && ./app"]
