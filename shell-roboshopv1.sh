#!/bin/bash

ami_id="ami-0055977a6e828a4f4"
instance_type="t3.micro"
domain_name="daws92ss.online"
hosted_zone_id="Z0382703CTHD24C325O4"

for instance in $@
do
   echo "creating instance: $intsance"
done