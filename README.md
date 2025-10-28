# DevOps Course Project

Automated Deployment of a Web Application using DevOps Tools

## Project Overview
This project demonstrates an end-to-end DevOps pipeline for automating the deployment of a simple web application using modern DevOps tools and Azure cloud infrastructure.

## Technologies Used
- Git/GitHub - Version Control
- Docker - Containerization
- Azure Container Registry (ACR) - Container Registry
- Azure Kubernetes Service (AKS) - Container Orchestration
- Terraform - Infrastructure as Code
- Ansible - Configuration Management
- GitHub Actions/Jenkins - CI/CD Pipeline

## Project Structure
```
RUB/
├── .github/
│   └── workflows/
│       └── ci-cd.yml           # GitHub Actions CI/CD pipeline
├── ansible/
│   ├── ansible.cfg             # Ansible configuration
│   └── deploy-playbook.yml     # Ansible playbook for K8s deployment
├── k8s/
│   ├── deployment.yaml         # Kubernetes deployment manifest
│   └── service.yaml            # Kubernetes service manifest
├── terraform/
│   ├── main.tf                 # Terraform main configuration
│   ├── outputs.tf              # Terraform outputs
│   └── terraform.tfvars        # Terraform variables (gitignored)
├── index.html                  # Simple web application
├── Dockerfile                  # Docker configuration
├── .gitignore                  # Git ignore rules
├── .dockerignore               # Docker ignore rules
└── README.md                   # This file
```

## Quick Start Guide

### Priority 1: Git Push

1. Initialize Git repository:
```bash
git init
```

2. Add files and commit:
```bash
git add .
git commit -m "Initial commit: Add simple web application with Docker support"
```

3. Connect to GitHub (replace with your repo URL):
```bash
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
git branch -M main
git push -u origin main
```

### Priority 2: Dockerize

1. Build Docker image:
```bash
docker build -t devops-webapp:latest .
```

2. Run container locally:
```bash
docker run -d -p 8080:80 devops-webapp:latest
```

3. Test the application:
```bash
# Open browser and visit: http://localhost:8080
```

4. Stop the container:
```bash
docker ps  # Find the container ID
docker stop <container-id>
```

### Priority 3: Push to Azure Container Registry

1. Install Azure CLI (if not installed):
```bash
# For Ubuntu/Debian
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# For other systems, visit: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli
```

2. Login to Azure:
```bash
az login
```

3. Create Azure Container Registry (if needed):
```bash
# Set variables
RESOURCE_GROUP="devops-rg"
ACR_NAME="devopsacr<your-unique-id>"  # Must be globally unique
LOCATION="eastus"

# Create resource group
az group create --name $RESOURCE_GROUP --location $LOCATION

# Create ACR
az acr create --resource-group $RESOURCE_GROUP --name $ACR_NAME --sku Basic
```

4. Login to ACR:
```bash
az acr login --name $ACR_NAME
```

5. Tag and push image:
```bash
# Get ACR login server
ACR_LOGIN_SERVER=$(az acr show --name $ACR_NAME --query loginServer --output tsv)

# Tag image
docker tag devops-webapp:latest $ACR_LOGIN_SERVER/devops-webapp:v1

# Push to ACR
docker push $ACR_LOGIN_SERVER/devops-webapp:v1
```

6. Verify image in ACR:
```bash
az acr repository list --name $ACR_NAME --output table
az acr repository show-tags --name $ACR_NAME --repository devops-webapp --output table
```

## Phase 3: Infrastructure as Code (Terraform)

### Prerequisites
- Azure CLI installed and logged in
- Terraform installed ([Download here](https://www.terraform.io/downloads))

### Steps

1. Update Terraform variables:
```bash
# Edit terraform/terraform.tfvars and add your Azure subscription ID
# Get your subscription ID:
az account show --query id -o tsv
```

2. Initialize Terraform:
```bash
cd terraform
terraform init
```

3. Review the infrastructure plan:
```bash
terraform plan
```

4. Apply the Terraform configuration:
```bash
terraform apply
```
Type `yes` when prompted.

This will create:
- Resource Group
- Azure Container Registry (ACR)
- Azure Kubernetes Service (AKS) cluster with 1 node

5. View outputs:
```bash
terraform output
```

6. Configure kubectl to connect to AKS:
```bash
az aks get-credentials --resource-group devops-rg --name devops-aks-cluster
```

7. Verify AKS connection:
```bash
kubectl cluster-info
kubectl get nodes
```

## Phase 4: Configuration Management (Ansible)

### Prerequisites
- Ansible installed: `sudo apt install ansible -y` (Ubuntu/Debian)
- kubectl configured with AKS credentials
- Docker image pushed to ACR

### Update Kubernetes manifests

Before deploying, update the image name in `k8s/deployment.yaml`:
```bash
# Replace with your ACR login server
ACR_LOGIN_SERVER=$(az acr show --name YOUR_ACR_NAME --query loginServer --output tsv)
sed -i "s|image:.*|image: $ACR_LOGIN_SERVER/devops-webapp:v1|g" k8s/deployment.yaml
```

### Deploy using Ansible

1. Navigate to ansible directory:
```bash
cd ansible
```

2. Run the Ansible playbook:
```bash
ansible-playbook deploy-playbook.yml
```

This playbook will:
- Verify kubectl is installed
- Check AKS cluster connectivity
- Apply Kubernetes deployment manifest
- Apply Kubernetes service manifest
- Wait for deployment to be ready
- Display deployment, pods, and service status
- Get LoadBalancer external IP

### Manual deployment (alternative)

If you prefer to deploy manually without Ansible:
```bash
# Apply manifests
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml

# Check status
kubectl rollout status deployment/devops-webapp-deployment
kubectl get pods
kubectl get svc
```

## Phase 5: CI/CD Pipeline (GitHub Actions)

### Setup GitHub Secrets

1. Create Azure Service Principal:
```bash
az ad sp create-for-rbac --name "github-actions-devops" --role contributor \
  --scopes /subscriptions/YOUR_SUBSCRIPTION_ID/resourceGroups/devops-rg \
  --sdk-auth
```

2. Copy the JSON output and add it as a GitHub secret:
   - Go to your GitHub repository
   - Settings → Secrets and variables → Actions
   - Click "New repository secret"
   - Name: `AZURE_CREDENTIALS`
   - Value: Paste the JSON output from step 1

3. Update workflow variables:
   - Edit `.github/workflows/ci-cd.yml`
   - Update `ACR_NAME` with your ACR name

### How the Pipeline Works

The CI/CD pipeline triggers on:
- Push to `main` branch
- Pull requests to `main`
- Manual workflow dispatch

Pipeline stages:
1. **Build and Push**: Builds Docker image and pushes to ACR
2. **Deploy to AKS**: Deploys the new image to AKS cluster

### Trigger the Pipeline

```bash
# Make a change to index.html
git add .
git commit -m "Update application"
git push origin main
```

The pipeline will automatically:
1. Build the Docker image
2. Push to Azure Container Registry
3. Deploy to AKS
4. Verify deployment
5. Display application URL

### Monitor Pipeline

- Go to your GitHub repository
- Click "Actions" tab
- View running/completed workflows

## Phase 6: Deployment Validation and Testing

### Verify Deployment

1. Check pods are running:
```bash
kubectl get pods -l app=devops-webapp
```

Expected output:
```
NAME                                        READY   STATUS    RESTARTS   AGE
devops-webapp-deployment-xxxxxxxxxx-xxxxx   1/1     Running   0          2m
devops-webapp-deployment-xxxxxxxxxx-xxxxx   1/1     Running   0          2m
devops-webapp-deployment-xxxxxxxxxx-xxxxx   1/1     Running   0          2m
```

2. Check deployment status:
```bash
kubectl get deployment devops-webapp-deployment
```

Expected output:
```
NAME                       READY   UP-TO-DATE   AVAILABLE   AGE
devops-webapp-deployment   3/3     3            3           5m
```

3. Check service and get LoadBalancer IP:
```bash
kubectl get svc devops-webapp-service
```

Expected output:
```
NAME                    TYPE           CLUSTER-IP     EXTERNAL-IP      PORT(S)        AGE
devops-webapp-service   LoadBalancer   10.0.xxx.xxx   20.xxx.xxx.xxx   80:xxxxx/TCP   5m
```

Note: EXTERNAL-IP may show `<pending>` for a few minutes while Azure provisions the LoadBalancer.

### Access the Application

Once you have the EXTERNAL-IP:
```bash
# Get the external IP
EXTERNAL_IP=$(kubectl get svc devops-webapp-service -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

# Display URL
echo "Application URL: http://$EXTERNAL_IP"

# Test the application
curl http://$EXTERNAL_IP
```

Open your browser and navigate to `http://<EXTERNAL-IP>` to see your deployed application.

### Additional Verification Commands

```bash
# View pod logs
kubectl logs -l app=devops-webapp

# Describe deployment
kubectl describe deployment devops-webapp-deployment

# Describe service
kubectl describe svc devops-webapp-service

# Check events
kubectl get events --sort-by='.lastTimestamp'

# View resource usage
kubectl top pods -l app=devops-webapp
```

## Phase 7: Cleanup and Resource Destruction

After completing the project and taking screenshots, destroy resources to avoid Azure costs:

### Destroy Kubernetes Resources

```bash
kubectl delete -f k8s/service.yaml
kubectl delete -f k8s/deployment.yaml
```

### Destroy Azure Infrastructure

```bash
cd terraform
terraform destroy
```

Type `yes` when prompted. This will delete:
- AKS cluster
- Azure Container Registry
- Resource Group
- All associated resources

### Verify Cleanup

```bash
# Check resource groups
az group list --output table

# Verify the devops-rg is deleted
az group show --name devops-rg
```

## Useful Commands

### Docker Commands
```bash
# List images
docker images

# List running containers
docker ps

# List all containers
docker ps -a

# Remove container
docker rm <container-id>

# Remove image
docker rmi <image-id>

# View logs
docker logs <container-id>
```

### Git Commands
```bash
# Check status
git status

# View commit history
git log --oneline

# Create new branch
git checkout -b feature-branch

# Push branch
git push origin feature-branch
```

### Azure Commands
```bash
# List resource groups
az group list --output table

# List ACR
az acr list --output table

# List images in ACR
az acr repository list --name $ACR_NAME --output table

# Get AKS credentials
az aks get-credentials --resource-group devops-rg --name devops-aks-cluster
```

### Terraform Commands
```bash
# Initialize Terraform
terraform init

# Format Terraform files
terraform fmt

# Validate configuration
terraform validate

# Plan infrastructure changes
terraform plan

# Apply changes
terraform apply

# Show current state
terraform show

# List resources
terraform state list

# Destroy all resources
terraform destroy

# View outputs
terraform output
```

### Kubernetes Commands
```bash
# Get cluster info
kubectl cluster-info

# Get nodes
kubectl get nodes

# Get all resources
kubectl get all

# Get pods
kubectl get pods
kubectl get pods -l app=devops-webapp

# Get deployments
kubectl get deployment

# Get services
kubectl get svc

# Describe resources
kubectl describe pod <pod-name>
kubectl describe deployment devops-webapp-deployment
kubectl describe svc devops-webapp-service

# View logs
kubectl logs <pod-name>
kubectl logs -l app=devops-webapp
kubectl logs -f <pod-name>  # Follow logs

# Execute commands in pod
kubectl exec -it <pod-name> -- /bin/sh

# Scale deployment
kubectl scale deployment devops-webapp-deployment --replicas=5

# Check rollout status
kubectl rollout status deployment/devops-webapp-deployment

# View rollout history
kubectl rollout history deployment/devops-webapp-deployment

# Delete resources
kubectl delete -f k8s/deployment.yaml
kubectl delete -f k8s/service.yaml
```

### Ansible Commands
```bash
# Run playbook
ansible-playbook deploy-playbook.yml

# Run with verbose output
ansible-playbook deploy-playbook.yml -v
ansible-playbook deploy-playbook.yml -vvv  # More verbose

# Check syntax
ansible-playbook deploy-playbook.yml --syntax-check

# Dry run (check mode)
ansible-playbook deploy-playbook.yml --check
```

## Troubleshooting

### Docker Build Issues
- Ensure Docker daemon is running: `sudo systemctl status docker`
- Check Dockerfile syntax
- Verify index.html exists

### ACR Push Issues
- Ensure you're logged in: `az acr login --name $ACR_NAME`
- Verify ACR name is correct
- Check Azure subscription is active

### Git Push Issues
- Verify remote URL: `git remote -v`
- Check GitHub authentication
- Ensure you have push permissions

### Terraform Issues
- **State lock errors**: Wait for other operations to complete or use `terraform force-unlock`
- **Resource already exists**: Import existing resource or destroy manually
- **Invalid credentials**: Run `az login` again
- **Insufficient permissions**: Ensure your Azure account has Contributor role
- Check Terraform logs: `TF_LOG=DEBUG terraform apply`

### Kubernetes Issues
- **Pods not running**: Check with `kubectl describe pod <pod-name>`
- **ImagePullBackOff error**: Ensure ACR credentials are configured correctly
- **CrashLoopBackOff**: Check pod logs with `kubectl logs <pod-name>`
- **Service has no external IP**: Wait a few minutes, Azure is provisioning the LoadBalancer
- **Can't connect to cluster**: Run `az aks get-credentials` again

### Ansible Issues
- **kubectl not found**: Install kubectl: `az aks install-cli`
- **Connection refused**: Ensure you have AKS credentials configured
- **Playbook fails**: Run with `-vvv` for detailed output
- **Module not found**: Install required Python packages

### GitHub Actions Issues
- **Workflow not triggering**: Check branch name is `main` (not `master`)
- **Azure login fails**: Verify `AZURE_CREDENTIALS` secret is set correctly
- **ACR push fails**: Check ACR name matches in workflow file
- **Deployment fails**: Check AKS cluster is running and accessible

## Quick Reference - Complete Workflow

### First Time Setup
```bash
# 1. Docker setup
docker build -t devops-webapp:latest .
docker run -d -p 8080:80 devops-webapp:latest

# 2. Azure login
az login

# 3. Terraform - Create infrastructure
cd terraform
# Edit terraform.tfvars with your subscription ID
terraform init
terraform apply

# 4. Configure kubectl
az aks get-credentials --resource-group devops-rg --name devops-aks-cluster

# 5. Push image to ACR
ACR_NAME="your-acr-name"
ACR_LOGIN_SERVER=$(az acr show --name $ACR_NAME --query loginServer --output tsv)
az acr login --name $ACR_NAME
docker tag devops-webapp:latest $ACR_LOGIN_SERVER/devops-webapp:v1
docker push $ACR_LOGIN_SERVER/devops-webapp:v1

# 6. Update K8s deployment manifest
sed -i "s|image:.*|image: $ACR_LOGIN_SERVER/devops-webapp:v1|g" ../k8s/deployment.yaml

# 7. Deploy with Ansible
cd ../ansible
ansible-playbook deploy-playbook.yml

# 8. Verify deployment
kubectl get pods
kubectl get svc

# 9. Get application URL
kubectl get svc devops-webapp-service
```

### Daily Development Workflow (with CI/CD)
```bash
# 1. Make changes to code
vim index.html

# 2. Test locally
docker build -t devops-webapp:latest .
docker run -d -p 8080:80 devops-webapp:latest

# 3. Commit and push (triggers CI/CD automatically)
git add .
git commit -m "Update application"
git push origin main

# 4. Monitor pipeline in GitHub Actions

# 5. Verify deployment
kubectl get pods
kubectl get svc
```

## Author
DevOps Course Project

## License
MIT
