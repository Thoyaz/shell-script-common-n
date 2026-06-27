#!/bin/bash

source ./common.sh

SERVICE_NAME="payment"

CHECK_ROOT_USER_STATUS
VALIDATE $? "Check weather the user is root user or not"

PYTHON_SETUP

RESTART_SERVICE
VALIDATE $? "Restart ${SERVICE_NAME}"
