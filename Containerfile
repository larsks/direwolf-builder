FROM docker.io/debian:trixie AS builder

ARG DIREWOLF_VERSION=1.8.1

RUN apt-get update && \
	DEBIAN_FRONTEND=noninteractive apt-get -y install \
	build-essential \
	libavahi-client-dev \
	libavahi-common-dev \
	libavahi-core-dev \
	libasound2-dev \
	libhamlib-dev \
	libudev-dev \
	gpsd \
	cmake \
	libax25-dev \
  curl \
	&& \
	apt-get clean

WORKDIR /src
RUN curl -o direwolf.tar.gz -L https://github.com/wb2osz/direwolf/archive/refs/tags/${DIREWOLF_VERSION}.tar.gz
RUN tar --strip-components=1 -xf direwolf.tar.gz
RUN mkdir -p build && cd build && cmake .. && cmake --build . --config Release
RUN cd build && make install

FROM docker.io/debian:trixie

COPY --from=builder /usr/local/ /usr/local/

RUN apt-get update && \
  DEBIAN_FRONTEND=noninteractive apt-get -y install \
    gpsd \
    libhamlib4t64 \
    libasound2t64 \
    libavahi-common3 \
    libavahi-client3 \
    && \
    apt-get clean

RUN useradd -m -c 'Direwolf User' direwolf
USER direwolf

ENTRYPOINT ["/usr/local/bin/direwolf", "-t", "0"]
