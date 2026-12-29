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

dnf module disable nodejs -y &>> $logs_file
dnf module enable nodejs:24 -y &>> $logs_file
dnf install nodejs -y &>> $logs_file
validate $? "Installing the nodejs"

id roboshop &>> $logs_file
if [ $? -ne 0 ]; then
   useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>> $logs_file
   validate $? "Creating a user to roboshop"
else 
   echo -e "$(timestamp) [INFO] System user roboshop already exists..${Y}SKIPPING${N}"
fi

rm -rf /app
validate $? "Removing old code"

mkdir -p /app
validate $? "creating app directory"

curl -L -o /tmp/cart.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/cart-v4.zip
validate $? "creating a cart"

cd /app
unzip /tmp/cart.zip &>> $logs_file
validate $? "unzipped cart"

npm install &>> $logs_file
validate $? "installing dependencies"

sed -i "s/Domain_Name/$domain_name/g" "$script_dir/cart.service" 
cp "$script_dir/cart.service" /etc/systemd/system/cart.service &>> $logs_file

systemctl daemon-reload &>> $logs_file
systemctl enable cart &>> $logs_file
systemctl start cart &>> $logs_file
validate $? "Enabled and started cart"


systemctl restart cart
validate $? "Restarted cart"

echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
echo "$(timestamp) [INFO] === Script Started Execution ===" | tee -a $logs_file
