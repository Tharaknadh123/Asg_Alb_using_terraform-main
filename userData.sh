#!/bin/bash
yum update -y
yum install -y httpd
systemctl start httpd
systemctl enable httpd
echo "From Home page $(hostname -f)" > /var/www/html/index.html