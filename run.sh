#!/bin/sh

set -e;

cleanup() {
    umount /mnt || :;
    fsck -t ext4 -y /srv/data.img || :;
    fsync /srv/data.img || :;
}

trap cleanup EXIT;
trap 'exit 130' INT TERM;

egress_rules() {
    cat <<'EOF' | sed 's/^        //'
        table inet egress {
            chain output {
                type filter hook output priority filter; policy drop;
                oifname "lo" accept;
                ct state established,related accept;
                icmpv6 type { nd-neighbor-solicit, nd-neighbor-advert, nd-router-solicit } accept;
            }
        }
EOF
}

# disable egress
egress_rules | nft -ef -;

# mount disk
cleanup;
fuse2fs -o rw,nosuid,nodev,noexec,fakeroot /srv/data.img /mnt;

export XDG_CONFIG_HOME="/mnt/.config";
source ./.venv/bin/activate;

setpriv --bounding-set=-all --ambient-caps=-all --inh-caps=-all --no-new-privs \
    copyparty -c copyparty.conf;
