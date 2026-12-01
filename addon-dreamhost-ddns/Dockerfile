ARG BUILD_FROM=ghcr.io/home-assistant/base:3.22
FROM ${BUILD_FROM}
ARG BUILD_ARCH
ARG BUILD_VERSION=2.0.0
LABEL io.hass.type="app" io.hass.arch="${BUILD_ARCH}" io.hass.version="${BUILD_VERSION}"
COPY ./bin/${BUILD_ARCH}/dreamhost-ddns /usr/bin/dreamhost-ddns
COPY run.sh /run.sh
WORKDIR /
RUN chmod 0755 /run.sh /usr/bin/dreamhost-ddns
CMD ["/run.sh"]
