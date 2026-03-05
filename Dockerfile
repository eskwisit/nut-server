FROM python:3.10-slim

LABEL author='eskwisit'
LABEL description='Slim Docker container featuring embedded Nut server from blawar/nut latest release that works for most.'
LABEL repo='eskwisit/nut-server'
LABEL email='mru2683@gmail.com'

# Create non-root user
RUN groupadd -g 1000 nut && \
    useradd -u 1000 -g nut -m -d /app nut

WORKDIR /app

# Install build dependencies, fetch Nut, patch, install python deps, and cleanup
RUN apt-get update && apt-get -y install --no-install-recommends \
    curl \
    ca-certificates \
    gcc \
    libssl-dev \
    libcurl4-openssl-dev \
    zlib1g-dev \
    libjpeg-dev \
    && curl -L https://github.com/blawar/nut/archive/refs/tags/v3.3.tar.gz | tar -xz --strip-components=1 -C /app \
    && mv /app/conf/nut.default.conf /app/conf/nut.conf \
    && sed -i '/scan/c "scan": ["\/titles"]' /app/conf/nut.conf \
    && sed -i '/pyqt5/d' /app/requirements.txt \
    && sed -i '/qt-range-slider/d' /app/requirements.txt \
    && echo "markupsafe==2.0.1" >> /app/requirements.txt \
    && pip3 install -U --no-cache-dir pip \
    && pip3 install --no-cache-dir -r /app/requirements.txt \
    && apt-get purge -y --auto-remove curl gcc libssl-dev libcurl4-openssl-dev zlib1g-dev libjpeg-dev \
    && apt-get install -y --no-install-recommends libcurl4 libjpeg62-turbo \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /titles /app/_NSPOUT /app/conf \
    && chown -R nut:nut /app /titles

VOLUME [ "/titles", "/app/conf", "/app/_NSPOUT" ]

EXPOSE 9000

USER nut

CMD ["python3", "/app/nut.py", "--server"]
