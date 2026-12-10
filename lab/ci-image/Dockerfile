# The image every pipeline job runs in.
# Docker CLI (+ buildx, compose) talks to the host's Docker daemon;
# node is required by JavaScript actions such as actions/checkout.
FROM docker:cli
RUN apk add --no-cache bash git nodejs openssh-client curl ca-certificates
