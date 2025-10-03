#!/bin/bash -e

echo "Preparing PSEE drivers!"

mkdir -p repos
cd repos

# sensor drivers
if [ -d "rpi-sensor-drivers" ]; then
    echo "Skipping clone of rpi-sensor-drivers"
else
    git clone --branch release/v1.0.1 https://github.com/prophesee-ai/rpi-sensor-drivers.git
    cd rpi-sensor-drivers
    make prepare
    cd ..
fi

# openeb
rm -rf openeb
git clone https://github.com/prophesee-ai/openeb.git
cd openeb
git apply ../rpi-sensor-drivers/openeb-for-rpi.patch
cd ..

# copy to rpi
rsync -a "rpi-sensor-drivers" "${ROOTFS_DIR}/usr/src/"
rsync -a "openeb" "${ROOTFS_DIR}/usr/src/"

cd ..

echo "Preparing PSEE drivers done!"
