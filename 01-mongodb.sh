#!/bin/bash

source ./common.sh

CHECK_ROOT_USER_STATUS
VALIDATE $? "Check weather the user is root user or not"

MONGODB_SETUP
VALIDATE $? "MongoDB setup"
