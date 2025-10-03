#!/bin/bash -e

export KERNEL_VERSION=$(ls -v /lib/modules | tail -n1 | cut -d'+' -f1)+rpt-rpi-2712
export kernelver="${KERNEL_VERSION}"
export KERNELDIR=/usr/lib/modules/${KERNEL_VERSION}/build

echo "Building psee_sensor_drivers for kernel ${KERNEL_VERSION}!"

# build drivers
cd /usr/src/rpi-sensor-drivers
make all
if ! dkms status | grep psee_sensor_drivers; then 
    #dkms remove -m psee_sensor_drivers -v 1.0
    dkms add .
fi
dkms build -m psee_sensor_drivers -v 1.0.1 -k ${KERNEL_VERSION}
dkms install -m psee_sensor_drivers -v 1.0.1 -k ${KERNEL_VERSION}
cp rp5_setup_v4l.sh /home/pi/rp5_setup_v4l.sh

# dtbo installation sometimes fails with dkms, so we do it manually
if [ ! -f "/boot/overlays/genx320.dtbo" ] || [ ! -f "/boot/overlays/imx636.dtbo" ]; then
    echo "dkms has trouble installing dtbo files, installing manually"
    cp genx320.dtbo /boot/overlays/
    cp imx636.dtbo /boot/overlays/
    chmod 644 /boot/overlays/genx320.dtbo
    chmod 644 /boot/overlays/imx636.dtbo
else
    echo "dtbo files already installed"
fi  

echo 'export PSEE_VAR_V4L2_BSIZE=1' >> "/etc/profile.d/psee_envs.sh"
echo 'export V4L2_HEAP=vidbuf_cached' >> "/etc/profile.d/psee_envs.sh"
chmod +x "/etc/profile.d/psee_envs.sh"

# build openeb
export USER=pi
export SUDO_USER=pi
export CMAKE_LIBRARY_PATH=/usr/lib/aarch64-linux-gnu
export CMAKE_INCLUDE_PATH=/usr/include

echo "Building openeb"
cd /usr/src/openeb
if [ -d "/usr/local/share/metavision" ]; then
    echo "Skipping openeb"
else
    mkdir -p build && cd build
    cmake -DCMAKE_BUILD_TYPE=Release -DUSE_OPENGL_ES3=ON ..
    make -j12
    make install
fi

# cleanup
rm -rf /usr/src/rpi-sensor-drivers
rm -rf /usr/src/openeb

echo "Setting up drivers done!"
