#!/bin/bash

source ./common.sh

SERVICE_NAME="rabbitmq"

CHECK_ROOT_USER_STATUS
VALIDATE $? "Check weather the user is root user or not"

cp $CURRENT_DIR/rabbitmq.repo /etc/yum.repos.d/rabbitmq.repo

dnf install rabbitmq-server -y &>>$LOGS_FILE
VALIDATE $? "Installing RabbitMQ Server"

systemctl enable rabbitmq-server
systemctl start rabbitmq-server &>>$LOGS_FILE
VALIDATE $? "Starting RabbitMQ Service"

rabbitmqctl add_user roboshop roboshop123
rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*"
VALIDATE $? "Adding RabbitMQ User and Setting Permissions"