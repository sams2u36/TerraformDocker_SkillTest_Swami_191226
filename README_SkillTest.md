
Deploy a Multi-Service Node.js E-Commerce Application Using Terraform and Docker


1. Project Overview

This project provisions AWS cloud infrastructure using Terraform and deploys a containerized MERN-stack E-Commerce microservices application using Docker. All five application services (frontend, user-service, product-service, cart-service, and order-service) along with MongoDB run on an Ubuntu 22.04 EC2 instance inside a custom VPC, connected over an isolated Docker bridge network.

2. Architecture & Service Breakdown

![Alt text description](./Arch_swami.svg)

Containerized Services & Docker Hub Images

All images are built for linux/amd64 and hosted publicly on Docker Hub under sams4u36:

Service	Container Name	Port	Docker Hub Image	Key Routes / Role
Frontend
	frontend	80 / 3000	sams4u36/ecommerce-frontend:latest	React SPA + Nginx reverse proxy for /api/*
User Service
	user-service	3001	sams4u36/ecommerce-user-service:latest	/api/auth, /api/users (Registration, Login, JWT)
Product Service
	product-service	3002	sams4u36/ecommerce-product-service:latest	/api/products, /api/categories
Cart Service
	cart-service	3003	sams4u36/ecommerce-cart-service:latest	/api/cart
Order Service
	order-service	3004	sams4u36/ecommerce-order-service:latest	/api/orders, /api/payments
Database
	mongodb	27017	mongo:6 (Official)	Persistent document store for all microservices

Containerized Services & Docker Hub ImagesExport to Sheets

3. Repository Structure

Show Code
![Alt text description](./repo_swami.svg)

4. Step-by-Step Implementation


Phase 1: Containerization & Docker Hub Setup

1. Created individual Dockerfile definitions for the four Node.js backend microservices using node:18-alpine.
2. Configured a multi-stage Dockerfile and custom nginx.conf for the React frontend to:
	• Serve static production assets cleanly and handle client-side React Router paths (try_files $uri $uri/ /index.html).
	• Reverse-proxy /api/auth, /api/users, /api/products, /api/categories, /api/cart, /api/orders, and /api/payments to their respective backend containers over the internal Docker network.
3. Tested all containers locally on a shared bridge network (ecommerce-local-net) before building linux/amd64 images and pushing them to Docker Hub:bash
docker login

for svc in user-service product-service cart-service order-service; do
  docker build --platform linux/amd64 -t sams4u36/ecommerce-$svc:latest ./backend/$svc
  docker push sams4u36/ecommerce-$svc:latest
done

docker build --platform linux/amd64 -t sams4u36/ecommerce-frontend:latest ./frontend
docker push sams4u36/ecommerce-frontend:latest
Use code with caution.

Phase 2: Infrastructure Provisioning with Terraform

1. Network Layer (main.tf):
	• Created a custom VPC (10.0.0.0/16) with DNS hostnames enabled.
	• Created a public subnet (10.0.1.0/24) with map_public_ip_on_launch = true.
	• Attached an Internet Gateway and configured a public route table (0.0.0.0/0).
2. Security Group (ecommerce-sg):
	• Allowed inbound HTTP traffic on ports 80 and 3000 for public frontend access.
	• Allowed ports 3001–3004 for microservice communication and port 22 for administrative access.
3. Compute & Automated Deployment (aws_instance + user_data.sh):
	• Provisioned an Ubuntu 22.04 LTS (t3.micro) EC2 instance.
	• Passed user_data.sh via templatefile() to automatically install docker.io, create the ecommerce-net Docker bridge network, start mongo:6, and pull/run all five Docker Hub images with --restart always.
4. Execution Commands:bash
cd terraform
terraform init
terraform plan -var="dockerhub_user=sams4u36"
terraform apply -var="dockerhub_user=sams4u36" -auto-approve
Use code with caution.

5. Verification & Testing

1. Terraform Outputs: Confirmed terraform apply printed frontend_public_ip and frontend_url.
2. Container Health Check (on EC2):bash
docker ps
Use code with caution.
Verified all 6 containers (frontend, user-service, product-service, cart-service, order-service, and mongodb) were in Up status.
3. Endpoint & End-to-End UI Testing:
	• Accessed the live storefront via http://<frontend_public_ip> (and :3000).
	• Verified user registration (POST /api/auth/register), login (POST /api/auth/login), product browsing (GET /api/products), cart operations (POST /api/cart/:userId/items), and order placement (POST /api/orders).

6. Resource Cleanup

To prevent ongoing AWS charges after testing and capturing verification screenshots, all provisioned infrastructure was cleanly destroyed:
bash
cd terraform
terraform destroy -var="dockerhub_user=sams4u36" -auto-approve
Use code with caution.
