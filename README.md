# ZenithMiddleware Deployment Guide (us-east-2)

This repository contains everything you need to build, push, and deploy the `zenithMiddleware` service on AWS EKS.

## Files Overview
- **Dockerfile** – builds the Spring Boot JAR and runs it inside Amazon Corretto.
- **buildspec.yml** – automates build → push → deploy with AWS CodeBuild/CodePipeline.
- **k8/web/** – Kubernetes manifests (configmap, deployment, service, ingress, kustomization).

## CLI Commands for Deployment

### 1. Find your EKS cluster name
```bash
aws eks list-clusters --region us-east-2
```

### 2. Create an ECR repository (only first time)
```bash
aws ecr create-repository --repository-name zenithmiddleware --region us-east-2
```

### 3. Authenticate Docker to ECR
```bash
aws ecr get-login-password --region us-east-2 | docker login --username AWS --password-stdin 488532600686.dkr.ecr.us-east-2.amazonaws.com
```

### 4. Build & Push Image (locally, optional)
```bash
docker build -t zenithmiddleware .
docker tag zenithmiddleware:latest 488532600686.dkr.ecr.us-east-2.amazonaws.com/zenithmiddleware:latest
docker push 488532600686.dkr.ecr.us-east-2.amazonaws.com/zenithmiddleware:latest
```

### 5. Deploy Kubernetes Manifests (first-time setup)
```bash
aws eks update-kubeconfig --region us-east-2 --name <EKS_CLUSTER_NAME>
kubectl apply -k k8/web/
```

### 6. Check Deployment Status
```bash
kubectl get pods -n zenith-production
kubectl get svc -n zenith-production
kubectl get ingress -n zenith-production
```

### 7. Accessing APIs (Postman / Browser)
- Once Ingress is active, your API will be reachable at:
```
http://zenithmiddleware.buildbankng.com/
```
- Example (Postman):
  - Method: `GET`
  - URL: `http://zenithmiddleware.buildbankng.com/api/your-endpoint`
  - Headers/Body: depends on your Spring Boot controllers.

### 8. SSH to Bastion/EC2 (if you need to troubleshoot inside VPC)
```bash
ssh -i ~/Downloads/handyprod-prod.pem ubuntu@<EC2_PUBLIC_IP>
```

After the initial deployment, CodePipeline + CodeBuild will handle continuous delivery automatically.
