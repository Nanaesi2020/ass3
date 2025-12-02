# AWS ECS Fargate Deployment with Terraform IaC
## Assignment 3 - Nana

This project deploys a containerized Flask application on AWS ECS Fargate using **Infrastructure as Code (Terraform)** with a complete CI/CD pipeline.

---

## 🎯 Quick Setup Guide

### **Prerequisites**
- AWS Account with appropriate permissions
- GitHub account
- Terraform installed (v1.0+)
- AWS CLI configured
- Docker installed (for local testing)

### **Repository Information**
- **GitHub Repo:** https://github.com/Nanaesi2020/ass3.git
- **ECR Repository:** `nana/assignment3`
- **ECR URI:** `276713243373.dkr.ecr.us-east-1.amazonaws.com/nana/assignment3`

---

## 🚀 Step-by-Step Deployment

### **Step 1: Push Code to GitHub** ✅

```powershell
cd c:\Users\hinso\OneDrive\Desktop\Assingnment3

git init
git add .
git commit -m "Initial commit - AWS ECS Fargate with Terraform"
git branch -M main
git remote add origin https://github.com/Nanaesi2020/ass3.git
git push -u origin main
```

---

### **Step 2: Ensure ECR Repository Exists** ✅

Your ECR repository is already created: `nana/assignment3`

**Verify it:**
```powershell
aws ecr describe-repositories --repository-names nana/assignment3 --region us-east-1
```

**Confirm scan on push is enabled:**
```powershell
aws ecr put-image-scanning-configuration `
  --repository-name nana/assignment3 `
  --image-scanning-configuration scanOnPush=true `
  --region us-east-1
```

---

### **Step 3: Build and Push Initial Docker Image** ⚠️ IMPORTANT

Before deploying infrastructure, you MUST have an image in ECR because the ECS task definition references it.

```powershell
# Build the Docker image
docker build -t nana/assignment3 .

# Login to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 276713243373.dkr.ecr.us-east-1.amazonaws.com

# Tag the image
docker tag nana/assignment3:latest 276713243373.dkr.ecr.us-east-1.amazonaws.com/nana/assignment3:latest

# Push to ECR
docker push 276713243373.dkr.ecr.us-east-1.amazonaws.com/nana/assignment3:latest
```

**Verify the image:**
```powershell
aws ecr describe-images --repository-name nana/assignment3 --region us-east-1
```

---

### **Step 4: Update SNS Email in Terraform** 📧

Edit `terraform/pipeline.tf` line 81 and replace with your email:

```hcl
resource "aws_sns_topic_subscription" "pipeline_approvals_email" {
  topic_arn = aws_sns_topic.pipeline_approvals.arn
  protocol  = "email"
  endpoint  = "your-actual-email@example.com"  # ← CHANGE THIS
}
```

---

### **Step 5: Deploy Infrastructure with Terraform** 🏗️

```powershell
cd terraform

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration
terraform apply

# Type 'yes' when prompted
```

**This will create:**
- ✅ Custom VPC with public/private subnets (2 AZs)
- ✅ Internet Gateway & NAT Gateway
- ✅ Application Load Balancer
- ✅ Security Groups (ALB & ECS)
- ✅ ECS Fargate Cluster, Service, Task Definition
- ✅ Auto-scaling (2-4 tasks)
- ✅ CloudWatch Log Groups
- ✅ IAM Roles (4 roles)
- ✅ CodeBuild Project
- ✅ CodePipeline (4 stages: Source → **Approval** → Build → Deploy)
- ✅ S3 bucket for artifacts
- ✅ SNS topic for approvals
- ✅ VPC Endpoints (cost optimization)

**Deployment time:** ~10-15 minutes

---

### **Step 6: Activate GitHub Connection** 🔗 CRITICAL

After Terraform completes, you MUST activate the GitHub connection:

1. **Go to AWS Console:**
   ```
   AWS CodePipeline → Settings → Connections
   ```

2. **Find:** `nana-github-connection`

3. **Status will be:** `PENDING`

4. **Click:** "Update pending connection"

5. **Authorize:** Connect to your GitHub account and grant access to the `Nanaesi2020/ass3` repository

6. **Status should change to:** `AVAILABLE`

**Without this step, the pipeline CANNOT access your GitHub repository!**

---

### **Step 7: Confirm SNS Email Subscription** 📬

1. Check your email inbox
2. Look for email from "AWS Notifications"
3. Click "Confirm subscription" link
4. You'll now receive notifications when pipeline requires approval

---

### **Step 8: Access Your Application** 🌐

After Terraform completes, it will output the ALB URL:

```powershell
# Get the ALB URL from Terraform output
terraform output alb_url

# Or manually:
terraform output -raw alb_dns_name
```

**Open in browser:**
```
http://[ALB-DNS-NAME]
```

**Wait 3-5 minutes** for:
- ECS tasks to start
- Health checks to pass
- Target group registration

You should see: **"Hello from Nana ECS Container"**

---

### **Step 9: Test the CI/CD Pipeline** 🔄

#### **Trigger the Pipeline:**

1. Make a small change to `app.py`:
   ```python
   # Line 64 - update the message
   message = "Hello from Nana ECS Container - Updated!"
   ```

2. Commit and push:
   ```powershell
   git add app.py
   git commit -m "Test pipeline trigger"
   git push
   ```

#### **Watch the Pipeline Execute:**

1. **Go to AWS Console:**
   ```
   CodePipeline → Pipelines → nana-ecs-pipeline
   ```

2. **Observe the stages:**
   - ✅ **Source:** Pulls code from GitHub
   - ⏸️ **Approval:** Pauses and sends you an email
   - ⏳ **Build:** (waits for approval)
   - ⏳ **Deploy:** (waits for build)

3. **Manually Approve:**
   - Click "Review" button in Approval stage
   - Add optional comment
   - Click "Approve"

4. **Watch Build Stage:**
   - Builds Docker image
   - Scans for vulnerabilities
   - Pushes to ECR
   - Creates `imagedefinitions.json`

5. **Watch Deploy Stage:**
   - Updates ECS service
   - Performs rolling deployment
   - Maintains availability (50% min healthy)

**Pipeline execution time:** ~5-8 minutes

---

## 📸 Screenshots for Deliverables

### **Deliverable #3: CodePipeline Execution** (4 Marks)

**What to screenshot:**
1. Go to CodePipeline console
2. View your pipeline: `nana-ecs-pipeline`
3. Show successful execution with ALL 4 stages:
   - ✅ Source (succeeded)
   - ✅ Approval (approved - show timestamp)
   - ✅ Build (succeeded)
   - ✅ Deploy (succeeded)

**Tips:**
- Zoom out to show all stages in one screenshot
- Include the pipeline name at the top
- Show the execution ID and timestamp

---

### **Deliverable #4: buildspec.yml** (3 Marks)

**Already created and submitted** - Include the file content in your Word document.

**Key points to highlight:**
- ✅ ECR login command
- ✅ Docker build process
- ✅ Image tagging with commit hash
- ✅ Push to ECR
- ✅ Creates `imagedefinitions.json`

---

### **Deliverable #5: Container Scanning** (1 Mark)

**What to screenshot:**

1. **Go to ECR Console:**
   ```
   ECR → Repositories → nana/assignment3
   ```

2. **Click on the latest image** (tagged `latest` or commit hash)

3. **Navigate to "Vulnerabilities" tab**

4. **Screenshot showing:**
   - Scan status: "Complete" or "Scan successful"
   - Vulnerability counts (Critical, High, Medium, Low)
   - Scan timestamp

**Alternative view:**
```powershell
aws ecr describe-image-scan-findings `
  --repository-name nana/assignment3 `
  --image-id imageTag=latest `
  --region us-east-1
```

---

### **Deliverable #6: HA & Secure Architecture** (5 Marks)

**Multiple screenshots needed:**

#### **6a. VPC Overview:**
```
VPC → Your VPCs → nana-ecs-vpc
```
Screenshot showing:
- VPC ID
- CIDR block (10.0.0.0/16)
- DNS settings enabled

#### **6b. Subnets:**
```
VPC → Subnets
```
Screenshot showing:
- 2 Public subnets (10.0.1.0/24, 10.0.2.0/24)
- 2 Private subnets (10.0.10.0/24, 10.0.11.0/24)
- Different Availability Zones (us-east-1a, us-east-1b)

#### **6c. Route Tables:**
```
VPC → Route Tables
```
Screenshot showing:
- **Public RT:** Routes to Internet Gateway (0.0.0.0/0 → igw-xxx)
- **Private RT:** Routes to NAT Gateway (0.0.0.0/0 → nat-xxx)

#### **6d. Internet Gateway & NAT Gateway:**
```
VPC → Internet Gateways
VPC → NAT Gateways
```
Screenshot showing both attached to VPC

#### **6e. Security Groups:**
```
EC2 → Security Groups
```
Screenshot showing:
- **nana-alb-sg:**
  - Inbound: Port 80 from 0.0.0.0/0
  - Outbound: All traffic
- **nana-ecs-sg:**
  - Inbound: Port 80 from ALB security group only
  - Outbound: All traffic

#### **6f. Load Balancer:**
```
EC2 → Load Balancers → nana-ecs-alb
```
Screenshot showing:
- Status: Active
- Scheme: Internet-facing
- Availability Zones: 2 zones
- Security group attached

#### **6g. Target Group:**
```
EC2 → Target Groups → nana-ecs-tg
```
Screenshot showing:
- Target type: IP
- Health check: /health
- **Registered targets: 2 healthy** ← IMPORTANT

---

### **Deliverable #7: ECS Resources** (3 Marks)

#### **7a. ECS Cluster:**
```
ECS → Clusters → nana-ecs-cluster
```
Screenshot showing:
- Cluster name
- Status: Active
- Services: 1
- Tasks: 2 running

#### **7b. ECS Service:**
```
ECS → Clusters → nana-ecs-cluster → Services → nana-flask-service
```
Screenshot showing:
- Desired count: 2
- Running count: 2
- Launch type: Fargate
- Load balancer: Attached
- Subnets: Private subnets

#### **7c. ECS Tasks:**
```
ECS → Clusters → nana-ecs-cluster → Tasks tab
```
Screenshot showing:
- 2 tasks in "RUNNING" status
- Task IDs
- Private IP addresses
- Last status: RUNNING

#### **7d. Task Definition:**
```
ECS → Task Definitions → nana-flask-app-task
```
Screenshot showing:
- Container name: flask-app-container
- Image URI: ...nana/assignment3:latest
- Port: 80
- CPU: 256
- Memory: 512
- Environment variables

---

### **Deliverable #8: Application Running** (2 Marks)

**What to screenshot:**

1. **Open browser** and navigate to ALB URL:
   ```
   http://[your-alb-dns-name]
   ```

2. **Screenshot should show:**
   - ✅ URL bar with ALB DNS name (full URL visible)
   - ✅ Page content: "Hello from Nana ECS Container"
   - ✅ Container hostname
   - ✅ Timestamp
   - ✅ AWS region

3. **Bonus - Show Load Balancing:**
   - Refresh page multiple times
   - Take screenshots showing different container hostnames
   - This proves load balancer is distributing traffic

**Alternative - Show both containers:**

Use PowerShell to test:
```powershell
# Test 10 times and show different containers
1..10 | ForEach-Object {
  curl http://[ALB-DNS-NAME] | Select-String "Container Host"
}
```

---

## 🎯 Terraform Architecture Details

### **What Terraform Creates:**

| Resource Type | Resource Name | Purpose |
|--------------|---------------|---------|
| **Networking** | | |
| VPC | `nana-ecs-vpc` | Isolated network (10.0.0.0/16) |
| Public Subnets | `nana-public-subnet-1/2` | For ALB (2 AZs) |
| Private Subnets | `nana-private-subnet-1/2` | For ECS tasks (2 AZs) |
| Internet Gateway | `nana-igw` | Internet access for public subnet |
| NAT Gateway | `nana-nat` | Internet access for private subnet |
| Route Tables | Public & Private | Traffic routing |
| VPC Endpoints | ECR, S3, Logs | Cost optimization |
| **Security** | | |
| Security Groups | ALB, ECS, VPC Endpoints | Network security |
| IAM Roles | 4 roles | ECS, CodeBuild, CodePipeline |
| **Compute** | | |
| ECS Cluster | `nana-ecs-cluster` | Container orchestration |
| ECS Service | `nana-flask-service` | Manages tasks |
| Task Definition | `nana-flask-app-task` | Container specification |
| Auto Scaling | CPU & Memory policies | Scale 2-4 tasks |
| **Load Balancing** | | |
| ALB | `nana-ecs-alb` | Distributes traffic |
| Target Group | `nana-ecs-tg` | Health checks |
| Listener | Port 80 | HTTP traffic |
| **CI/CD** | | |
| CodePipeline | `nana-ecs-pipeline` | 4-stage pipeline |
| CodeBuild | `nana-flask-build` | Builds Docker image |
| S3 Bucket | Artifacts storage | Pipeline artifacts |
| CodeStar Connection | GitHub integration | Source code access |
| SNS Topic | Approval notifications | Email alerts |
| **Monitoring** | | |
| CloudWatch Logs | `/ecs/nana-flask-app` | Container logs |
| Container Insights | Enabled | ECS monitoring |

---

## 💰 Cost Optimization Features

Terraform implements several cost-saving measures:

1. **VPC Endpoints:** Avoids NAT Gateway data transfer charges for AWS services
2. **Minimal task size:** 0.25 vCPU, 0.5 GB memory (smallest Fargate size)
3. **Auto-scaling:** Only runs necessary containers
4. **S3 lifecycle:** Can add later for artifact cleanup
5. **CloudWatch retention:** 7 days only
6. **Small CodeBuild instance:** BUILD_GENERAL1_SMALL

**Estimated monthly cost:** ~$50-70 (mostly NAT Gateway and Fargate)

---

## 🔍 Useful Commands

### **View Infrastructure:**
```powershell
# Show all outputs
terraform output

# Show specific output
terraform output alb_url
terraform output ecs_cluster_name
terraform output codepipeline_url

# View state
terraform show

# List resources
terraform state list
```

### **Monitor Application:**
```powershell
# View ECS service
aws ecs describe-services `
  --cluster nana-ecs-cluster `
  --services nana-flask-service `
  --region us-east-1

# View running tasks
aws ecs list-tasks `
  --cluster nana-ecs-cluster `
  --service-name nana-flask-service `
  --region us-east-1

# View CloudWatch logs
aws logs tail /ecs/nana-flask-app --follow --region us-east-1
```

### **Test Application:**
```powershell
# Get ALB URL
$ALB_URL = terraform output -raw alb_dns_name

# Test health endpoint
curl http://$ALB_URL/health

# Test main endpoint
curl http://$ALB_URL/

# Test load balancing (run multiple times)
1..10 | ForEach-Object { curl http://$ALB_URL/ }
```

### **View Pipeline:**
```powershell
# Get pipeline status
aws codepipeline get-pipeline-state `
  --name nana-ecs-pipeline `
  --region us-east-1

# View recent executions
aws codepipeline list-pipeline-executions `
  --pipeline-name nana-ecs-pipeline `
  --max-items 5 `
  --region us-east-1
```

---

## 🗑️ Cleanup (IMPORTANT!)

**After taking all screenshots and completing the assignment:**

### **Step 1: Destroy Infrastructure**
```powershell
cd terraform

# Destroy all resources
terraform destroy

# Type 'yes' when prompted
```

### **Step 2: Manual Cleanup** (if needed)

Some resources may require manual deletion:

```powershell
# Delete ECR images
aws ecr batch-delete-image `
  --repository-name nana/assignment3 `
  --image-ids imageTag=latest `
  --region us-east-1

# Empty S3 bucket (if Terraform fails to delete)
aws s3 rm s3://nana-codepipeline-artifacts-276713243373 --recursive

# Delete CloudWatch log groups (if they remain)
aws logs delete-log-group --log-group-name /ecs/nana-flask-app --region us-east-1
aws logs delete-log-group --log-group-name /aws/codebuild/nana-flask-build --region us-east-1
```

### **Step 3: Verify Cleanup**
```powershell
# Check ECS clusters
aws ecs list-clusters --region us-east-1

# Check load balancers
aws elbv2 describe-load-balancers --region us-east-1

# Check NAT gateways (these cost money!)
aws ec2 describe-nat-gateways --region us-east-1

# Check Elastic IPs (unattached IPs cost money!)
aws ec2 describe-addresses --region us-east-1
```

---

## ❗ Troubleshooting

### **Issue: Terraform fails with "image not found"**
**Solution:** Push an image to ECR before running `terraform apply` (Step 3)

### **Issue: Pipeline stuck at Source stage**
**Solution:** Activate GitHub connection in AWS Console (Step 6)

### **Issue: Tasks won't start**
**Solution:** 
- Check CloudWatch logs: `/ecs/nana-flask-app`
- Verify image exists in ECR
- Check security group allows traffic from ALB

### **Issue: Health checks failing**
**Solution:**
- Verify `/health` endpoint works: `curl http://[task-ip]/health`
- Increase health check grace period in `ecs.tf`
- Check ECS security group allows port 80 from ALB

### **Issue: Can't access application**
**Solution:**
- Wait 5 minutes after deployment
- Use ALB DNS name (not task IPs)
- Check ALB security group allows inbound port 80
- Verify target group has healthy targets

### **Issue: CodeBuild fails**
**Solution:**
- Check buildspec.yml syntax
- Verify IAM role permissions
- Review CodeBuild logs in CloudWatch

---

## 📚 Additional Resources

- **Terraform AWS Provider:** https://registry.terraform.io/providers/hashicorp/aws/latest/docs
- **AWS ECS Best Practices:** https://docs.aws.amazon.com/AmazonECS/latest/bestpracticesguide/
- **CodePipeline Documentation:** https://docs.aws.amazon.com/codepipeline/
- **Well-Architected Framework:** https://aws.amazon.com/architecture/well-architected/

---

## ✅ Assignment Checklist

- [ ] Code pushed to GitHub
- [ ] ECR repository verified with scan enabled
- [ ] Initial Docker image pushed to ECR
- [ ] SNS email updated in Terraform
- [ ] `terraform apply` completed successfully
- [ ] GitHub connection activated
- [ ] SNS subscription confirmed
- [ ] Application accessible via ALB
- [ ] Pipeline triggered and tested
- [ ] Manual approval performed
- [ ] All 8 screenshots captured
- [ ] Dockerfile included in Word doc
- [ ] app.py included in Word doc
- [ ] Resources cleaned up (`terraform destroy`)

---

**Good luck with your assignment! 🎓**
