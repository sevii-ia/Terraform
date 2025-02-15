echo "Installing Apache2"
sudo apt update
sudo apt install -y apache2
sudo systemctl start apache2
sudo systemctl enable apache2