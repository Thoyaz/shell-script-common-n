#!/bin/bash

source ./common.sh

SERVICE_NAME="mysqld"

CHECK_ROOT_USER_STATUS
VALIDATE $? "Check weather the user is root user or not"

dnf install mysql-server -y &>>$LOGS_FILE
VALIDATE $? "Installing MySQL Server"


RESTART_SERVICE
VALIDATE $? "Starting MySQL Service"

# Password can be provided in the below command to avoid interactive prompt.
mysql_secure_installation --set-root-pass RoboShop@1 &>>$LOGS_FILE
VALIDATE $? "Setting MySQL root password"