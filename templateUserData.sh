#!/bin/bash
yum update -y
yum install -y httpd
systemctl start httpd
systemctl enable httpd
mkdir -p /var/www/html/products
echo "From Products page $(hostname -f)" > /var/www/html/products/index.html