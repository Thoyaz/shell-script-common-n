#!/bin/bash

source ./common.sh

SERVICE_NAME="user"

CHECK_ROOT_USER_STATUS
VALIDATE $? "Check weather the user is root user or not"

NODEJS_SETUP
VALIDATE $? "NodeJS Setup"

RESTART_SERVICE
VALIDATE $? "Restart the service"
