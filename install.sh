#!/bin/bash

mkdir src
vcs import src < autoware.repos
vcs import --recursive src < iino.repos

source /opt/ros/humble/setup.bash
source src/iino.universe/boot_scripts/setup.bash

pushd src/iino.universe/patch
./do_patch.py
popd

sudo rosdep init
sudo rm /etc/ros/rosdep/sources.list.d/20-default.list

rosdep update

rosdep install -y --from-paths src --ignore-src --rosdistro $ROS_DISTRO -r --skip-keys="python-inject-pip python-pip mqtt_bridge"

colcon build --symlink-install --cmake-args -DCMAKE_BUILD_TYPE=Release --parallel-workers 6

pushd src/iino.universe/tool
./inst_wx.py
popd

mkdir -p src/iino.scenario/data_bin
cp -r ~/enkaku src/iino.scenario/data_bin/
