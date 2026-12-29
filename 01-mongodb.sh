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
echo "Started execution at: $(date +"%F %T")" &>>logs_file

validate(){
   if [ $1 -ne 0 ]; then
      echo -e "${2}...${R}failed${N}" | tee -a $logs_file
      exit 1
    else 
      echo -e "${2}...${G}success${N}" | tee -a $logs_file
    fi
}

cp mongo.repo /etc/yum.repos.d/mongo.repo
validate $? "Adding mongo repo"

dnf install mongodb-org -y &>>logs_file
validate $? "Install MongoDB"

systemctl enable mongod &>>logs_file
systemctl start mongod &>>logs_file
validate $? "Enable and Start MongoDB"

sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongod.conf
vlaidate $? "updated the remotehost"

systemctl restart mongod
validate $? "Restarting MONGODB"
 

