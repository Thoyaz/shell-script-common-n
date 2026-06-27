#!/bin/bash

source ./common.sh

SERVICE_NAME="redis"

CHECK_ROOT_USER_STATUS
VALIDATE $? "Check weather the user is root user or not"

dnf module disable redis -y &>>$LOGS_FILE
dnf module enable redis:7 -y &>>$LOGS_FILE
VALIDATE $? "Enabling redis 7 module"

dnf install redis -y &>>$LOGS_FILE
VALIDATE $? "Install redis"

sed -i -e 's/127.0.0.1/0.0.0.0/g' -e '/protected-mode/ c protected-mode no' /etc/redis/redis.conf
VALIDATE $? "Change config of redis"

RESTART_SERVICE
VALIDATE $? "Restart resis"