#!/bin/bash

CURRENT_DIR=$(pwd)
USERID=$(id -u)
LOGS_FOLDER="/var/log/shell-roboshop"
LOGS_FILE="$LOGS_FOLDER/$0.log"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"
MONGO_SERVER=mongodb.tzpc.site
MYSQL_SERVER=mysql.tzpc.site

CHECK_ROOT_USER_STATUS(){
    if [ $USERID -ne 0 ]; then
        echo -e "$R Please run this script with root user access $N" | tee -a $LOGS_FILE
        exit 1
    fi
}

VALIDATE(){
    if [ $1 -ne 0 ]; then
        echo -e "$2 ... $R FAILURE $N" | tee -a $LOGS_FILE
        exit 1
    else
        echo -e "$2 ... $G SUCCESS $N" | tee -a $LOGS_FILE
    fi
}

mkdir -p $LOGS_FOLDER # Create Logs folder if does not exests

MONGODB_SETUP(){
    cp $CURRENT_DIR/mongo.repo /etc/yum.repos.d/mongo.repo

    dnf install mongodb-org -y 
    VALIDATE $? "Installing MongoDB"

    systemctl enable mongod 
    VALIDATE $? "Enable mongod service"
    systemctl start mongod 
    VALIDATE $? "Start mongod service"

    sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongod.conf
    VALIDATE $? "Updating MongoDB configuration"
    systemctl restart mongod
    VALIDATE $? "Restarting MongoDB service"
}

NODEJS_SETUP(){
    dnf module disable nodejs -y
    VALIDATE $? "Disabling Node.js module"

    dnf module enable nodejs:20 -y
    VALIDATE $? "Enabling nodejs 20 module"

    dnf install nodejs -y
    VALIDATE $? "Installing Node.js"

    id roboshop &>>$LOGS_FILE

    if [ $? -ne 0 ]; then
        useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
        VALIDATE $? "Adding roboshop system user"
    else
        echo -e "$Y roboshop system user already exists $N" | tee -a $LOGS_FILE
    fi


    mkdir -p /app 

    curl -o /tmp/${SERVICE_NAME}.zip https://roboshop-artifacts.s3.amazonaws.com/${SERVICE_NAME}-v3.zip 
    cd /app 
    rm -rf /app/*
    VALIDATE $? "Cleaning /app directory"
    unzip /tmp/${SERVICE_NAME}.zip
    VALIDATE $? "Extracting ${SERVICE_NAME} zip file"

    npm install 

    cp $CURRENT_DIR/${SERVICE_NAME}.service /etc/systemd/system/${SERVICE_NAME}.service

}


PYTHON_SETUP(){
    dnf install python3 gcc python3-devel -y
    VALIDATE $? "Installing Python3 and dependencies"

    id roboshop &>>$LOGS_FILE

    if [ $? -ne 0 ]; then
        useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
        VALIDATE $? "Adding roboshop system user"
    else
        echo -e "$Y roboshop system user already exists $N" | tee -a $LOGS_FILE
    fi

    mkdir -p /app &>>$LOGS_FILE
    VALIDATE $? "Creating /app directory"

    curl -L -o /tmp/${SERVICE_NAME}.zip https://roboshop-artifacts.s3.amazonaws.com/${SERVICE_NAME}-v3.zip 
    cd /app 
    unzip /tmp/${SERVICE_NAME}.zip

    cd /app 
    pip3 install -r requirements.txt

    cp $CURRENT_DIR/${SERVICE_NAME}.service /etc/systemd/system/${SERVICE_NAME}.service &>>$LOGS_FILE
}

RESTART_SERVICE(){
    systemctl daemon-reload
    systemctl enable $SERVICE_NAME  &>>$LOGS_FILE
    systemctl start $SERVICE_NAME   &>>$LOGS_FILE
    VALIDATE $? "Starting and enabling ${SERVICE_NAME}"
}