#!/bin/bash

user_id=$(id -u)
logs_floder="/var/log/roboshop"
logs_file="${logs_floder}/${0}.logs"
R="\e[32m"
G="\e[33m"
Y="\e[34m"
N="\e[0m"

if [ $user_id -ne 0 ]; then
   echo "Please run this script with the sudo access"
   exit
fi

mkdir -p $logs_floder

timestamp(){
    date "+%F %T"
}

validate(){
   if [ $1 -ne 0 ]; then
      echo -e "${timestamp} [ERROR] ${2}...${R}failed${N}" | tee -a $logs_file
      exit 1
    else 
      echo -e "${timestamp} [INFO] ${2}...${G}success${N}" | tee -a $logs_file
    fi
}

echo "$(timestamp) [INFO] === Script Started Execution ===" | tee -a $logs_file

dnf module disable nodejs -y
dnf module enable nodejs:24 -y
dnf install nodejs -y
validate $? "Installing the nodejs"

id roboshop
if [ $? -ne 0 ]; then
   useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logs_file
   validate $? "Creating a user to roboshop"
else 
   echo -e "System user roboshop already exists..${Y}SKIPPING${N}"
fi

echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
echo "$(timestamp) [INFO] === Script Started Execution ===" | tee -a $logs_file
