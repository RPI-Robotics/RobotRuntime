#!/usr/bin/env bash

if [ -z "$ROS_PATH" ]; then
    ROS_PATH="/opt/ros/jazzy/setup.bash"    
fi

source $ROS_PATH

PARAMS_ARRAY=($PARAMS)
REMAPS_ARRAY=($REMAPS)

if [ "$RUN_METHOD" == "run" ]; then
    if (( ${#PARAMS_ARRAY[@]} || ${#REMAPS_ARRAY[@]} )); then  # Check if there are args
        RUN_ARGS=("--ros-args")
        for param in "${PARAMS_ARRAY[@]}"; do
            RUN_ARGS+=("-p" $param)
        done
        for remap in "${REMAPS_ARRAY[@]}"; do
            RUN_ARGS+=("-r" $remap)
        done
    fi
    ros2 run $PACKAGE $FILE ${RUN_ARGS[@]}
elif [ "$RUN_METHOD" == "launch" ]; then
    ros2 launch $PACKAGE $FILE ${PARAMS[@]} ${REMAPS[@]}
else
    echo "Wrong RUN_METHOD argument: Use 'run' or 'launch'"
    echo $RUN_METHOD
    exit 1
fi