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

curl -L -o /tmp/catalogue.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/catalogue-v4.zip
validate $? "creating a catalogue"

cd /app
unzip /tmp/catalogue.zip &>> $logs_file
validate $? "unzipped catalogue"

npm install &>> $logs_file
validate $? "installing dependencies"


sed -i "s/Domain_Name/$domain_name/g" "$script_dir/catalogue.service" 
cp "$script_dir/catalogue.service" /etc/systemd/system/catalogue.service &>> $logs_file

systemctl daemon-reload &>> $logs_file
systemctl enable catalogue &>> $logs_file
systemctl start catalogue &>> $logs_file
validate $? "Enabled and started catalogue"

cp "$script_dir/mongo.repo" /etc/yum.repos.d/mongo.repo &>> $logs_file
validate $? "Adding Mongo repo"

dnf install mongodb-mongosh -y &>> $logs_file
validate $? "Installing mongodb"

product_count=$(mongosh --host "mongodb.${domain_name}" --quiet --eval 'db.getSiblingDB("catalogue").products.countDocuments()' 2>> "$logs_file" ) 
validate $? "connecting to mongodb"

if [ "$product_count" -ne 0 ]; then
   mongosh --host "mongodb."$domain_name" </app/db/master-data.js"
   validate $? "Loading products"
else 
   echo -e "$(timestamp) [INFO] products are already loaded...${Y}SKIPPING${N}"
fi

systemctl restart catalogue
validate $? "Restarted catalogue"

echo "$(timestamp) [INFO] Script completed in $SECONDS seconds"
echo "$(timestamp) [INFO] === Script Started Execution ===" | tee -a $logs_file
