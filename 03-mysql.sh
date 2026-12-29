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

echo "$(timestamp) [INFO] === Script Started Execution ==="

dnf module enable mysql:8.4 -y &>> $logs_file
dnf install mysql-server -y &>> $logs_file
validate $? "Installing Mysql"

systemctl enable mysqld
systemctl start mysqld
validate $? "Enabled and started Mysql"

mysql_secure_installation --set-root-pass 'RoboShop@1'
validate $? "Setup Mysql root password"

echo "$(timestamp) [INFO] Script completed in $Seconds seconds"
echo "$(timestamp) [INFO] === Script Started Execution ===" | tee -a $logs_file
