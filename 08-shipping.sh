#!/bin/bash

source ./common.sh

SERVICE_NAME="shipping"

CHECK_ROOT_USER_STATUS
VALIDATE $? "Check weather the user is root user or not"

dnf install maven -y &>>$LOGS_FILE
VALIDATE $? "Installing Maven"

id roboshop &>>$LOGS_FILE

if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
    VALIDATE $? "Adding roboshop system user"
else
    echo -e "$Y roboshop system user already exists $N" | tee -a $LOGS_FILE
fi


mkdir -p /app &>>$LOGS_FILE

curl -L -o /tmp/${SERVICE_NAME}.zip https://roboshop-artifacts.s3.amazonaws.com/${SERVICE_NAME}-v3.zip 
cd /app 
rm -rf /app/*
unzip /tmp/${SERVICE_NAME}.zip
VALIDATE $? "Unzip Code"

cd /app 
mvn clean package 
VALIDATE $? "Build Code"
mv target/${SERVICE_NAME}-1.0.jar ${SERVICE_NAME}.jar 

cp $CURRENT_DIR/${SERVICE_NAME}.service /etc/systemd/system/${SERVICE_NAME}.service &>>$LOGS_FILE

dnf install mysql -y 

mysql -h $MYSQL_HOST -uroot -pRoboShop@1 -e 'use cities'
if [ $? -ne 0 ]; then

    mysql -h ${MYSQL_SERVER} -uroot -pRoboShop@1 < /app/db/schema.sql &>>$LOGS_FILE
    mysql -h ${MYSQL_SERVER} -uroot -pRoboShop@1 < /app/db/app-user.sql &>>$LOGS_FILE
    mysql -h ${MYSQL_SERVER} -uroot -pRoboShop@1 < /app/db/master-data.sql &>>$LOGS_FILE
    VALIDATE $? "Loaded data into MySQL"
else
    echo -e "data is already loaded ... $Y SKIPPING $N"
fi

RESTART_SERVICE
VALIDATE $? "Restarting ${SERVICE_NAME}"