#!/bin/bash

source ./common.sh

SERVICE_NAME="nginx"

CHECK_ROOT_USER_STATUS
VALIDATE $? "Check weather the user is root user or not"

dnf module disable nginx -y
dnf module enable nginx:1.24 -y
dnf install nginx -y

rm -rf /usr/share/nginx/html/* 
curl -o /tmp/frontend.zip https://roboshop-artifacts.s3.amazonaws.com/frontend-v3.zip

cd /usr/share/nginx/html 
unzip /tmp/frontend.zip

cp $CURRENT_DIR/nginx.conf /etc/nginx/nginx.conf

RESTART_SERVICE
VALIDATE $? "Restart nginx for frontend"