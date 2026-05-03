#!/bin/sh

set -e;

podman run -it --name copyparty-browse --rm \
    --cap-add SYS_ADMIN --device /dev/fuse -v ./copyparty-account.conf:/srv/copyparty-account.conf:ro -v ./data.img:/srv/data.img:rw alpine:latest sh;
