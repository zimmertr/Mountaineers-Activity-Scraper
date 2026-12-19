FROM mirror.gcr.io/library/python:3.15-slim@sha256:edf7a1601bb0a16398470e692a3461bd80d83507b1ca2b7a2715382d867478b4

# The base image lags Debian's security fixes, and the image scan refuses a
# fixable High. APP_COMMIT, which the release sets, changes on every build, and
# BuildKit keys a RUN on the build arguments in scope, so a layer cache can't
# freeze this layer and keep a fixed CVE out.
ARG APP_COMMIT=unknown
RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .

# The base image bundles setuptools and wheel, which carry fixable High CVEs
# that fail the image scan. Every dependency installs as a wheel and nothing
# imports them at runtime, so they go once the install is done.
RUN pip install --no-cache-dir -r requirements.txt \
    && pip uninstall -y setuptools wheel

COPY src/mountaineers_activity_scraper /app/mountaineers_activity_scraper

ENTRYPOINT ["python3", "-m", "mountaineers_activity_scraper.cli"]
