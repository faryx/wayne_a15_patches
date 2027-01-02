#!/usr/bin/env bash
cd ~/axionos || exit 1
export ANDROID_KEY_PATH="$PWD/vendor/lineage-priv/keys"
export BUILD_NUMBER="${BUILD_NUMBER:-20270102}"
export GOGC=25
export GOMEMLIMIT=6GiB

# Keep ServerHive's native RBE config from /etc/profile.d/Z97-rbe4.sh
unset RBE_remote_disabled
unset RBE_exec_strategy

echo "=== START $(date -u) ==="
echo "USE_RBE=${USE_RBE:-unset} RBE_service=${RBE_service:-unset} BUILD_NUMBER=${BUILD_NUMBER}"
source build/envsetup.sh
axion wayne user va || exit 2
echo "=== STARTING MKA BACON (user/release-keys/VANILLA) $(date -u) ==="
mka bacon
rc=$?
echo "=== END $(date -u) EXIT=$rc ==="
exit $rc
