#!/bin/bash

source ./common.sh

SERVICE_NAME="catalogue"


CHECK_ROOT_USER_STATUS
VALIDATE $? "Check weather the user is root user or not"

NODEJS_SETUP
VALIDATE $? "NodeJS Setup"

cp $CURRENT_DIR/mongo.repo /etc/yum.repos.d/mongo.repo
dnf install mongodb-mongosh -y
VALIDATE $? "Installing MongoDB Shell"

CHECK_DB=$(mongosh --host $MONGO_SERVER --quiet  --eval 'db.getMongo().getDBNames().indexOf("catalogue")')
echo "checking if catalogue database exists: $CHECK_DB" | tee -a $LOGS_FILE
if [ $CHECK_DB -le 0 ]; then
    mongosh --host $MONGO_SERVER </app/db/master-data.js
    VALIDATE $? "Loading products"
else
    echo -e "$Y Database already exists $N" | tee -a $LOGS_FILE
fi

RESTART_SERVICE #restarts the service