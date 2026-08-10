# Tutorial image for LadybugDB.
#
# LadybugDB is an EMBEDDED database — there is no server to run. This image
# bundles the three things you need to work with it:
#
#   1. the `lbug` interactive shell
#   2. the `ladybug` Python package
#   3. the `@ladybugdb/core` Node.js package
#
# The database itself is just a directory on disk, mounted at /data.

FROM python:3.12-slim

ARG LADYBUG_VERSION=0.19.1

RUN apt-get update -qq \
 && apt-get install -y -qq --no-install-recommends \
      curl ca-certificates nodejs npm \
 && rm -rf /var/lib/apt/lists/*

# The `lbug` CLI, installed to /usr/local/bin/lbug
RUN curl -sSL https://install.ladybugdb.com | bash

# Python client
RUN pip install --no-cache-dir "ladybug==${LADYBUG_VERSION}" pandas pyarrow

# Node.js client, installed globally so NODE_PATH picks it up
RUN npm install -g --silent @ladybugdb/core
ENV NODE_PATH=/usr/local/lib/node_modules

WORKDIR /work

# Keep the container alive so `docker compose exec` works. The database is a
# directory under /data; nothing is listening on a port.
CMD ["sleep", "infinity"]
