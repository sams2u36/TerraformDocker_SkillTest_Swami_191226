#!/bin/bash
set -e

apt-get update -y
apt-get install -y docker.io
systemctl start docker
systemctl enable docker
usermod -aG docker ubuntu

docker network create ecommerce-net

# 1. Start MongoDB container
docker run -d --name mongodb --network ecommerce-net --restart always mongo:6

# 2. Start Backend Services (using container names instead of localhost)
docker run -d --name user-service --network ecommerce-net -p 3001:3001 --restart always \
  -e PORT=3001 \
  -e MONGODB_URI=mongodb://mongodb:27017/ecommerce_users \
  -e JWT_SECRET=your-jwt-secret-key \
  ${dockerhub_user}/ecommerce-user-serviceatest:latest

docker run -d --name product-service --network ecommerce-net -p 3002:3002 --restart always \
  -e PORT=3002 \
  -e MONGODB_URI=mongodb://mongodb:27017/ecommerce_products \
  ${dockerhub_user}/ecommerce-product-serviceatest:latest

docker run -d --name cart-service --network ecommerce-net -p 3003:3003 --restart always \
  -e PORT=3003 \
  -e MONGODB_URI=mongodb://mongodb:27017/ecommerce_carts \
  -e PRODUCT_SERVICE_URL=http://product-service:3002 \
  ${dockerhub_user}/ecommerce-cart-serviceatest:latest

docker run -d --name order-service --network ecommerce-net -p 3004:3004 --restart always \
  -e PORT=3004 \
  -e MONGODB_URI=mongodb://mongodb:27017/ecommerce_orders \
  -e CART_SERVICE_URL=http://cart-service:3003 \
  -e PRODUCT_SERVICE_URL=http://product-service:3002 \
  -e USER_SERVICE_URL=http://user-service:3001 \
  ${dockerhub_user}/ecommerce-order-serviceatest:latest

# 3. Start Frontend
docker run -d --name frontend --network ecommerce-net -p 80:80 -p 3000:80 --restart always \
  ${dockerhub_user}/ecommerce-frontend:latest
