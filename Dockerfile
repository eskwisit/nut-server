FROM python:3.10-slim

LABEL author='eskwisit'
LABEL description='Slim Docker container featuring embedded Nut server from blawar/nut latest release that works for most.'
LABEL repo='eskwisit/nut-server'
LABEL email='mru2683@gmail.com'

ARG NUT_VERSION=3.3
ARG NUT_SHA256=3d8e8723c13385e098c9c76e2417e8e5a1ca3c51176b42a5d443ba9432dbc28b

# Prepare Nut install
RUN apt-get update && apt-get -y install --no-install-recommends \
	ca-certificates \
	gosu \
	wget \
	unzip \
	gcc \
	libssl-dev \
	libcurl4-openssl-dev \
	zlib1g-dev \
	libjpeg-dev

# Fetch Nut codebase and verify its integrity
RUN wget -O nut.zip "https://github.com/blawar/nut/archive/refs/tags/v${NUT_VERSION}.zip"
RUN echo "${NUT_SHA256}  nut.zip" | sha256sum -c -
RUN unzip nut.zip -d /root
RUN mv "/root/nut-${NUT_VERSION}" /root/nut

# Edit config
RUN mv /root/nut/conf/nut.default.conf /root/nut/conf/nut.conf
RUN sed -i '/scan/c "scan": ["\/titles"]' /root/nut/conf/nut.conf
# Local drive access lets any authenticated client read arbitrary paths of the
# container filesystem and disables ".." traversal checks
RUN sed -i '/enableLocalDriveAccess/c "enableLocalDriveAccess": 0,' /root/nut/conf/nut.conf
# Upstream ships a users.conf holding the default guest/guest account; the
# entrypoint generates a real one instead
RUN rm -f /root/nut/conf/users.conf
# Keep a pristine copy outside of the volumes so the entrypoint can restore it
RUN mkdir -p /opt/nut-defaults && cp /root/nut/conf/nut.conf /opt/nut-defaults/nut.conf

# Remove GUI packages
RUN sed -i '/pyqt5/d' /root/nut/requirements.txt
RUN sed -i '/qt-range-slider/d' /root/nut/requirements.txt

# Update dependencies carrying known vulnerabilities
RUN sed -i '/^requests/c requests>=2.32.3' /root/nut/requirements.txt
RUN sed -i '/^Pillow/c Pillow>=10.3.0' /root/nut/requirements.txt
RUN sed -i '/^urllib3/c urllib3>=1.26.19,<2' /root/nut/requirements.txt

# Add missing requirements
RUN echo markupsafe==2.0.1 >>/root/nut/requirements.txt

# Install project dependencies
RUN pip3 install -U --no-cache-dir pip
RUN pip3 install --no-cache-dir -r /root/nut/requirements.txt

# Drop the build toolchain and the bundled Nintendo shop client certificate,
# which holds a private key and is only used by the CDN downloader
RUN rm -f /root/nut/ShopN.pem
RUN apt-get purge -y --auto-remove wget unzip gcc libssl-dev libcurl4-openssl-dev zlib1g-dev libjpeg-dev
RUN apt-get install -y --no-install-recommends libcurl4 libjpeg62-turbo
RUN apt-get clean && rm -rf /var/lib/apt/lists/* /root/nut.zip

# Run the server as an unprivileged user
RUN groupadd -g 1000 nut && useradd -u 1000 -g nut -M -d /root/nut nut
RUN chmod 711 /root
RUN mkdir -p /titles /root/nut/_NSPOUT && chown -R nut:nut /titles /root/nut

COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod 755 /usr/local/bin/docker-entrypoint.sh

VOLUME [ "/titles", "/root/nut/conf", "/root/nut/_NSPOUT" ]

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["python3", "/root/nut/nut.py", "--server"]
