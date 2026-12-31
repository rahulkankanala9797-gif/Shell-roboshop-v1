#!/bin/bash

user_id=$(id -u)
logs_floder="/var/log/roboshop"
logs_file="${logs_floder}/${0}.logs"
domain_name="daws92ss.online"
script_dir=$(dirname "$(realpath "$0")" )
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

dnf module disable nginx -y &>> $logs_file
dnf module enable nginx:1.26 -y &>> $logs_file
dnf install nginx -y &>> $logs_file
validate $? "Installing nginx"

systemctl enable nginx &>> $logs_file
systemctl start nginx &>> $logs_file
validate $? "Enabled and start nginx"

rm -rf /usr/share/nginx/html/* &>> $logs_file
validate $? "Removing default file"

curl -L -o /tmp/frontend.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/frontend-v4.zip
validate $? "creating a frontend"

cd /usr/share/nginx/html
unzip /tmp/frontend.zip &>> $logs_file
validate $? "unzipped frontend"

sed -i "s/Domain_Name/$domain_name/g" "$script_dir/roboshop.config" 
cp "$script_dir/roboshop.config" /etc/nginx/default.d/roboshop.conf
validate $? "copied roboshop config"

nginx -t &>> $logs_file
validate $? ""
systemctl restart nginx &>> $logs_file

echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
echo "$(timestamp) [INFO] === Script Started Execution ===" | tee -a $logs_file
