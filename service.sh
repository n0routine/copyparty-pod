#!/bin/sh

set -e;

name_img="copyparty-img";
name_cnt="copyparty-cnt";

podman build -t "$name_img" .;
podman run --name "$name_cnt" --rmi \
    --read-only --security-opt no-new-privileges --security-opt unmask=none --cap-drop=ALL --pids-limit=128 --memory=2g --memory-swap=2g --cpus=1.0 --ulimit nofile=1024:2048 --tmpfs /mnt:rw,mode=1777,nosuid,nodev,noexec \
    --userns=keep-id --network "pasta:--host-lo-to-ns-lo,--map-host-loopback,none,--map-guest-addr,none,-T,none,-U,none" \
    --cap-add SETPCAP --cap-add SYS_ADMIN --cap-add NET_ADMIN --device /dev/fuse -v ./copyparty-account.conf:/srv/copyparty-account.conf:ro -v ./data.img:/srv/data.img:rw -p 127.0.0.1:7000:8080 \
    "$name_img";
