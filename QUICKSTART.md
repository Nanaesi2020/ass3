# Quick Start - Terraform Deployment

## Prerequisites Checklist
- [ ] AWS CLI configured with credentials
- [ ] Terraform installed (1.0+)
- [ ] Docker installed
- [ ] Git installed
- [ ] GitHub repository created

---

## 5-Minute Deployment

### 1. Push to GitHub
```powershell
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/Nanaesi2020/ass3.git
git push -u origin main
```

### 2. Build & Push Initial Image
```powershell
# Build
docker build -t nana/assignment3 .

# Login to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 276713243373.dkr.ecr.us-east-1.amazonaws.com

# Tag & Push
docker tag nana/assignment3:latest 276713243373.dkr.ecr.us-east-1.amazonaws.com/nana/assignment3:latest
docker push 276713243373.dkr.ecr.us-east-1.amazonaws.com/nana/assignment3:latest
```

### 3. Update SNS Email
Edit `terraform/pipeline.tf` line 81 with your email

### 4. Deploy with Terraform
```powershell
cd terraform
terraform init
terraform apply
# Type 'yes'
```

### 5. Activate GitHub Connection
- AWS Console → CodePipeline → Settings → Connections
- Find: `nana-github-connection`
- Click "Update pending connection"
- Authorize GitHub

### 6. Confirm SNS Email
Check email and confirm subscription

### 7. Get Application URL
```powershell
terraform output alb_url
```

Open in browser (wait 3-5 minutes)

---

## Test Pipeline

```powershell
# Make a change
echo "# test" >> README.md

# Push to trigger pipeline
git add .
git commit -m "Test pipeline"
git push

# Watch in AWS Console:
# CodePipeline → nana-ecs-pipeline
# Approve when it pauses at Approval stage
```

---

## Get Screenshots

### Deliverable 3: Pipeline (4 stages)
CodePipeline → nana-ecs-pipeline → Show successful execution

### Deliverable 5: Container Scanning
ECR → nana/assignment3 → Latest image → Vulnerabilities tab

### Deliverable 6: Architecture
- VPC → Show VPC, subnets, route tables
- EC2 → Security Groups → Show ALB & ECS SGs
- EC2 → Load Balancers → Show ALB
- EC2 → Target Groups → Show 2 healthy targets

### Deliverable 7: ECS
- ECS → Clusters → nana-ecs-cluster
- Show: Cluster, Service, Tasks (2 running)

### Deliverable 8: Application
Browser → http://[ALB-URL] → Show "Hello from Nana"

---

## Cleanup

```powershell
cd terraform
terraform destroy
# Type 'yes'
```

---

## Useful Commands

```powershell
# View all outputs
terraform output

# Check ECS service
aws ecs describe-services --cluster nana-ecs-cluster --services nana-flask-service --region us-east-1

# View logs
aws logs tail /ecs/nana-flask-app --follow --region us-east-1

# Test application
curl http://$(terraform output -raw alb_dns_name)/health
```

---

## Troubleshooting Quick Fixes

**Tasks won't start?**
```powershell
aws logs tail /ecs/nana-flask-app --follow
```

**Pipeline stuck?**
- Activate GitHub connection in AWS Console

**Can't access app?**
- Wait 5 minutes for health checks
- Check target group has healthy targets

**Terraform fails?**
- Ensure image exists in ECR first
- Check AWS credentials: `aws sts get-caller-identity`

---

See `TERRAFORM_DEPLOYMENT_GUIDE.md` for detailed explanations.
