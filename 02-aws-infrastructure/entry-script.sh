#!/bin/bash
# User data script — runs on first boot

# Update packages
sudo yum update -y

# Install Docker
sudo amazon-linux-extras install docker -y
sudo systemctl start docker
sudo systemctl enable docker

# Add ec2-user to docker group (no sudo needed for docker commands)
sudo usermod -aG docker ec2-user

# Run nginx container on port 8080
sudo docker run -d -p 8080:80 nginx
