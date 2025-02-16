#!/bin/bash

echo "Installing MySQL"
sudo apt update
sudo apt install -y mysql-server
sudo systemctl start mysql
sudo systemctl enable mysql