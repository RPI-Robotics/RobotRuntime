#!/usr/bin/env bash

if [ -z "$ROS_PATH" ]; then
    ROS_PATH="/opt/ros/jazzy/setup.bash"    
fi

source $ROS_PATH

if [ "$RUN_METHOD" == "run" ]; then

    # Right now, only can have --param args
    # We should implement the rest, like --remap
# This should work but I haven't yet tested it
    if (( ${#ARGS[@]})); then # Check if there are args
        RUN_ARGS=("--ros-args")
        for arg in "${ARGS[@]}"; do
            RUN_ARGS+=("-p" $arg)
        done
    fi
    ros2 run $PACKAGE $FILE $RUN_ARGS

elif [ "$RUN_METHOD" == "launch" ]; then
    ros2 launch $PACKAGE $FILE ${ARGS[@]}

else
    echo "Wrong RUN_METHOD argument: Use 'run' or 'launch'"
    exit 1
fi