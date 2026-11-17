#!/usr/bin/env bash
#TODO we should make this crash when it recieves bad input or bad responses from commands

RUNTIME_FP=/usr/local/bin/RobotRuntime.bash

echo "Checking for Robot Runtime executable..."
if [[ ! -f "$RUNTIME_FP" ]]; then
    echo "Runtime executable missing, creating at $RUNTIME_FP"
    install -D RobotRuntime.bash "$RUNTIME_FP"
fi

read -p "Robot Name: " ROBOT_NAME
ROBOT_NAME="${ROBOT_NAME// /_}" # Swaps spaces for underscores

echo "Checking configuration for: $ROBOT_NAME"
CONFIG_FP=/etc/RobotRuntime/$ROBOT_NAME.env

if [[ ! -f "$CONFIG_FP" ]]; then
    echo "$ROBOT_NAME configuration missing, creating at $CONFIG_FP"
    read -p "Path to ros2 setup.bash: " ROS_PATH
    while true; do
        read -r -p "What ros2 executable method to use? (run/launch): " response
        case "${response}" in
            run|launch)
                break
                ;;
            *)
                echo "Invalid input. Please enter 'run' or 'launch'. This is case-sensitive."
                ;;
        esac
    done


    tmpfile=$(mktemp)
    sed -e "s/__ROSPATH__/$ROS_PATH/g" \
        -e "s/__METHOD__/$RUN_METHOD/g" \
        template.env > "$tmpfile"
    sudo install -D "$tmpfile" "$CONFIG_FP"
    rm -f "$tmpfile"
    echo "To add launch arguments, please edit $CONFIG_FP:ARGS"
fi

tmpfile=$(mktemp)
sed -e "s/__USER__/$USER/g" \
    -e "s/__ROBOT_NAME__/$ROBOT_NAME/g" \
    robot-runtime-template.service > "$tmpfile"
sudo install -D "$tmpfile" "/etc/systemd/system/robot-runtime-$ROBOT_NAME.service"
rm -f "$tmpfile"

sudo systemctl daemon-reload

read "Type 'yes' to start the robotcode now" START_ROBOT

if [["$START_ROBOT" == "yes"]]; then
    NOW_FLAG="--now"
fi

sudo systemctl enable $NOW_FLAG robot-runtime-$ROBOT_NAME.service

echo "Installation complete."
echo "To edit your configuration, you may edit $CONFIG_FP."
echo "To start/stop your robotcode, please use systemctl to manage robot-runtime-$ROBOT_NAME.service" # TODO make a cli that easily manages this for the end-user