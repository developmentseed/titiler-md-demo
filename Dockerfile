FROM ghcr.io/astral-sh/uv:0.13.11@sha256:1ea230654c80de5037be1cee4885211349a1cbae3606d4d69c9bd975783759e1 AS uv

FROM python:3.12-slim-trixie@sha256:5b5fe805d367f8f5a359ded6ab2652b7f9a206453ee6ee789c0045ba6ec15016
# rasterio's wheel links against libexpat, which the slim base does not include.
RUN apt update && apt upgrade -y \
  && apt install libexpat1 -y \
  && rm -rf /var/lib/apt/lists/*

ENV CURL_CA_BUNDLE /etc/ssl/certs/ca-certificates.crt

COPY runtimes/ /tmp/runtimes
RUN --mount=from=uv,source=/uv,target=/usr/local/bin/uv \
    UV_PROJECT_ENVIRONMENT=/usr/local uv sync --project /tmp/runtimes --locked --no-editable --no-cache --compile-bytecode --extra server
# The app runs without pip, so it stays out of the image.
RUN rm -rf /tmp/runtimes && python -m pip uninstall -y pip setuptools wheel

RUN groupadd -g 1000 user && \
    useradd -u 1000 -g user -s /bin/bash -m user

USER user

ENV HOST 0.0.0.0
ENV PORT 80

CMD uvicorn titiler_md_demo.main:app --host ${HOST} --port ${PORT}
