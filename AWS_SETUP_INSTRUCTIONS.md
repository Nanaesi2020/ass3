# AWS ECS Fargate Deployment - Manual Setup Guide
## Assignment 3 - Cloud Infrastructure

**IMPORTANT:** Replace `[YourLastName]` with your actual last name throughout this guide!

---

## 📝 Before You Begin

### Step 1: Update Your Code
1. Open `app.py`
2. Line 64: Change `"Hello from [YourLastName] ECS Container"` to use your actual last name
3. Save the file

### Step 2: Push Code to GitHub
```powershell
cd c:\Users\hinso\OneDrive\Desktop\Assingnment3
git init
git add .
git commit -m "Initial commit - ECS Flask application"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git
git push -u origin main
```

---

## 🔧 AWS Manual Setup Steps (In Order)

### **1. Create ECR Repository**
**Service:** Amazon ECR

1. Navigate to ECR in AWS Console
2. Click "Create repository"
3. Settings:
   - Visibility: **Private**
   - Repository name: `[yourlastname]-flask-app`
   - ✅ Enable "Scan on push" (for container security scanning)
   - ✅ Enable "KMS encryption"
4. Click "Create repository"
5. **Save the repository URI** (you'll need this later)

---

### **2. Create Custom VPC**
**Service:** VPC

#### VPC Settings:
- Name: `[yourlastname]-ecs-vpc`
- IPv4 CIDR: `10.0.0.0/16`
- Tenancy: Default

#### Create Subnets:

**Public Subnets (for ALB):**
- Public Subnet 1: `10.0.1.0/24` (AZ: us-east-1a)
- Public Subnet 2: `10.0.2.0/24` (AZ: us-east-1b)

**Private Subnets (for ECS Tasks):**
- Private Subnet 1: `10.0.10.0/24` (AZ: us-east-1a)
- Private Subnet 2: `10.0.11.0/24` (AZ: us-east-1b)

#### Create Internet Gateway:
1. Name: `[yourlastname]-igw`
2. Attach to your VPC

#### Create NAT Gateway:
1. Name: `[yourlastname]-nat`
2. Subnet: Public Subnet 1
3. Allocate Elastic IP

#### Route Tables:

**Public Route Table:**
- Name: `[yourlastname]-public-rt`
- Routes:
  - `10.0.0.0/16` → local
  - `0.0.0.0/0` → Internet Gateway
- Associate with Public Subnets 1 & 2

**Private Route Table:**
- Name: `[yourlastname]-private-rt`
- Routes:
  - `10.0.0.0/16` → local
  - `0.0.0.0/0` → NAT Gateway
- Associate with Private Subnets 1 & 2

---

### **3. Create Security Groups**

#### ALB Security Group:
- Name: `[yourlastname]-alb-sg`
- VPC: Your custom VPC
- Inbound Rules:
  - HTTP (80) from 0.0.0.0/0
  - HTTPS (443) from 0.0.0.0/0 (optional)
- Outbound Rules:
  - All traffic to ECS Security Group

#### ECS Security Group:
- Name: `[yourlastname]-ecs-sg`
- VPC: Your custom VPC
- Inbound Rules:
  - Port 80 from ALB Security Group only
- Outbound Rules:
  - HTTPS (443) to 0.0.0.0/0 (for ECR, CloudWatch)

---

### **4. Create Application Load Balancer**
**Service:** EC2 > Load Balancers

1. Click "Create Load Balancer" → Application Load Balancer
2. Settings:
   - Name: `[yourlastname]-ecs-alb`
   - Scheme: **Internet-facing**
   - IP address type: IPv4
   - VPC: Your custom VPC
   - Availability Zones: Select both AZs with **Public Subnets**
   - Security Group: ALB Security Group

3. Create Target Group:
   - Target type: **IP addresses** (required for Fargate)
   - Name: `[yourlastname]-ecs-tg`
   - Protocol: HTTP
   - Port: 80
   - VPC: Your custom VPC
   - Health check path: `/health`
   - Health check interval: 30 seconds
   - Healthy threshold: 2
   - Unhealthy threshold: 3
   - **Don't register targets yet** (ECS will do this automatically)

4. Attach target group to ALB listener (port 80)

---

### **5. Create IAM Roles**

#### A. ECS Task Execution Role:
**Purpose:** Allows ECS to pull images from ECR and send logs to CloudWatch

1. Service: IAM > Roles
2. Create role:
   - Trusted entity: **ECS Task**
   - Name: `[yourlastname]-ecsTaskExecutionRole`
   - Attach policies:
     - `AmazonECSTaskExecutionRolePolicy`
     - `AmazonEC2ContainerRegistryReadOnly`
     - `CloudWatchLogsFullAccess`

#### B. ECS Task Role:
**Purpose:** Allows containers to access AWS services

1. Create role:
   - Trusted entity: **ECS Task**
   - Name: `[yourlastname]-ecsTaskRole`
   - Attach policies:
     - `CloudWatchLogsFullAccess` (minimum)

#### C. CodeBuild Service Role:
1. Create role:
   - Trusted entity: **CodeBuild**
   - Name: `[yourlastname]-codebuild-role`
   - Attach policies:
     - `AmazonEC2ContainerRegistryPowerUser`
     - `CloudWatchLogsFullAccess`
   - Add inline policy for ECR login and S3:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ecr:GetAuthorizationToken",
        "ecr:BatchCheckLayerAvailability",
        "ecr:GetDownloadUrlForLayer",
        "ecr:BatchGetImage",
        "ecr:PutImage",
        "ecr:InitiateLayerUpload",
        "ecr:UploadLayerPart",
        "ecr:CompleteLayerUpload"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject"
      ],
      "Resource": "arn:aws:s3:::codepipeline-*/*"
    }
  ]
}
```

#### D. CodePipeline Service Role:
1. Create role:
   - Trusted entity: **CodePipeline**
   - Name: `[yourlastname]-codepipeline-role`
   - Attach policies:
     - `AWSCodePipelineFullAccess`
   - Add inline policy:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "codebuild:BatchGetBuilds",
        "codebuild:StartBuild",
        "ecs:*",
        "iam:PassRole",
        "s3:*"
      ],
      "Resource": "*"
    }
  ]
}
```

---

### **6. Create CloudWatch Log Group**
**Service:** CloudWatch > Log groups

1. Create log group:
   - Name: `/ecs/flask-app`
   - Retention: 7 days (or your preference)

---

### **7. Create ECS Cluster**
**Service:** Amazon ECS

1. Click "Create Cluster"
2. Settings:
   - Cluster name: `[yourlastname]-ecs-cluster`
   - Infrastructure: **AWS Fargate (serverless)**
   - Enable CloudWatch Container Insights (optional, costs extra)
3. Click "Create"

---

### **8. Create CodeBuild Project**
**Service:** AWS CodeBuild

1. Click "Create build project"
2. Project configuration:
   - Project name: `[yourlastname]-flask-build`
   - Description: "Build and push Flask container to ECR"

3. Source:
   - Source provider: **GitHub**
   - Connect to GitHub (authorize if needed)
   - Repository: Select your repository
   - Branch: `main`

4. Environment:
   - Environment image: **Managed image**
   - Operating system: **Amazon Linux 2**
   - Runtime: **Standard**
   - Image: **aws/codebuild/standard:7.0** (latest)
   - Image version: Always use the latest
   - ✅ **Privileged** (required for Docker builds)
   - Service role: Select the CodeBuild role you created
   
5. Environment variables (add these):
   ```
   AWS_ACCOUNT_ID = [Your AWS Account ID]
   AWS_DEFAULT_REGION = us-east-1
   IMAGE_REPO_NAME = [yourlastname]-flask-app
   IMAGE_TAG = latest
   ```

6. Buildspec:
   - Build specifications: **Use a buildspec file**
   - Buildspec name: `buildspec.yml`

7. Artifacts:
   - Type: **Amazon S3** (CodePipeline will manage this)

8. Logs:
   - CloudWatch logs: Enabled
   - Group name: `/aws/codebuild/[yourlastname]-flask-build`

9. Click "Create build project"

---

### **9. Create ECS Task Definition**
**Service:** Amazon ECS > Task Definitions

1. Click "Create new Task Definition"
2. Task definition family: `[yourlastname]-flask-app-task`
3. Launch type: **AWS Fargate**
4. Operating system: **Linux**
5. Task size:
   - CPU: **0.25 vCPU** (256)
   - Memory: **0.5 GB** (512)
6. Task execution role: Select your `ecsTaskExecutionRole`
7. Task role: Select your `ecsTaskRole`

8. Container definition:
   - Name: `flask-app-container`
   - Image URI: `[ACCOUNT_ID].dkr.ecr.us-east-1.amazonaws.com/[yourlastname]-flask-app:latest`
   - Port mappings: **80** (TCP)
   - Environment variables:
     - `AWS_REGION` = `us-east-1`
     - `PORT` = `80`
   - Log collection:
     - Log driver: **awslogs**
     - Log group: `/ecs/flask-app`
     - Region: `us-east-1`
     - Stream prefix: `ecs`

9. Click "Create"

---

### **10. Create ECS Service**
**Service:** Amazon ECS

1. Navigate to your cluster
2. Click "Create" under Services
3. Deployment configuration:
   - Launch type: **Fargate**
   - Task definition: Select your task definition (latest revision)
   - Service name: `[yourlastname]-flask-service`
   - Desired tasks: **2** (for high availability)

4. Deployment options:
   - Min healthy percent: **50**
   - Max percent: **200**
   - Deployment type: **Rolling update**

5. Networking:
   - VPC: Your custom VPC
   - Subnets: Select **Private Subnets 1 & 2**
   - Security group: ECS Security Group
   - Public IP: **Disabled** (using NAT Gateway)

6. Load balancing:
   - Load balancer type: **Application Load Balancer**
   - Load balancer: Select your ALB
   - Container: `flask-app-container:80:80`
   - Target group: Select your target group
   - Health check grace period: **60** seconds

7. Auto Scaling:
   - Service auto scaling: **Yes**
   - Minimum tasks: **2**
   - Maximum tasks: **4**
   - Scaling policy:
     - Policy name: `cpu-scaling`
     - Target value: **70%**
     - Metric: **ECS Service Average CPU**
     - Scale-in cooldown: 300 seconds
     - Scale-out cooldown: 60 seconds

8. Click "Create"

**Wait 5-10 minutes** for tasks to start and register with ALB

---

### **11. Create CodePipeline**
**Service:** AWS CodePipeline

1. Click "Create pipeline"
2. Pipeline settings:
   - Pipeline name: `[yourlastname]-ecs-pipeline`
   - Service role: Select your CodePipeline role
   - Artifact store: **Default location** (S3)

#### Stage 1: Source
- Source provider: **GitHub (Version 2)**
- Connection: Create new or use existing GitHub connection
- Repository: Your repository
- Branch: `main`
- Output artifact: `SourceArtifact`
- Trigger: **Push in branch**

#### Stage 2: **Manual Approval** (REQUIRED FOR DELIVERABLE)
- Click "Add stage"
- Stage name: `Approval`
- Action:
  - Action name: `ManualApproval`
  - Action provider: **Manual approval**
  - SNS topic (optional): Create one to get email notifications
  - Comments: "Review changes before building"

#### Stage 3: Build
- Action name: `Build`
- Action provider: **AWS CodeBuild**
- Input artifacts: `SourceArtifact`
- Project name: Select your CodeBuild project
- Output artifacts: `BuildArtifact`

#### Stage 4: Deploy
- Action name: `Deploy`
- Action provider: **Amazon ECS**
- Input artifacts: `BuildArtifact`
- Cluster name: Your ECS cluster
- Service name: Your ECS service
- Image definitions file: `imagedefinitions.json`

3. Click "Create pipeline"

---

## 🎯 Testing Your Deployment

### 1. Verify ECR Image Scanning:
1. Go to ECR → Your repository
2. Click on your latest image
3. Check "Scan results" tab
4. **Screenshot this for deliverable #5**

### 2. Test Pipeline:
1. Make a small change to `app.py` (update text or styling)
2. Commit and push to GitHub:
   ```powershell
   git add .
   git commit -m "Test pipeline"
   git push
   ```
3. Watch CodePipeline execute:
   - Source stage should succeed
   - **Approval stage will pause** - manually approve it
   - Build stage will build and push to ECR
   - Deploy stage will update ECS service
4. **Screenshot the complete pipeline for deliverable #3**

### 3. View Application:
1. Get ALB DNS name:
   - EC2 → Load Balancers → Your ALB → DNS name
2. Open in browser: `http://[ALB-DNS-NAME]`
3. **Screenshot for deliverable #8**
4. Refresh multiple times - you should see different container hostnames (load balancing)

---

## 📸 Screenshots Required for Submission

1. ✅ **Dockerfile** (already created - include in doc)
2. ✅ **app.py file** (already created - include in doc)
3. ✅ **CodePipeline successful execution** - All 4 stages (Source, Approval, Build, Deploy)
4. ✅ **buildspec.yml** (already created - include in doc)
5. ✅ **ECR scan results** - showing vulnerability scan completed
6. ✅ **VPC Architecture** - Screenshot of:
   - VPC with CIDR
   - Public & Private subnets
   - Route tables
   - Internet Gateway & NAT Gateway
   - Security Groups (ALB & ECS)
   - Target Group health status
7. ✅ **ECS Resources** - Screenshot of:
   - ECS Cluster overview
   - ECS Service (showing 2 running tasks)
   - Task Definition details
8. ✅ **Application running** - Browser showing your app via ALB DNS

---

## 💰 Cost Optimization Tips

- Use t3.micro for NAT instance instead of NAT Gateway (cheaper)
- Set ECS task count to minimum needed (2 for HA)
- Delete resources immediately after screenshots
- Use smallest Fargate task size (0.25 vCPU, 0.5 GB)
- Set short CloudWatch log retention (7 days)

---

## 🗑️ Cleanup (IMPORTANT!)

Delete in this order:
1. ECS Service (set desired count to 0 first)
2. ECS Cluster
3. Application Load Balancer
4. Target Group
5. NAT Gateway (release Elastic IP)
6. Internet Gateway (detach first)
7. Subnets
8. Route Tables
9. VPC
10. Security Groups
11. CodePipeline
12. CodeBuild Project
13. ECR Repository (delete images first)
14. CloudWatch Log Groups
15. IAM Roles

---

## ⚠️ Common Issues & Solutions

**Issue:** ECS tasks fail to start
- Check security group allows traffic from ALB
- Verify NAT Gateway is properly configured
- Check CloudWatch logs: `/ecs/flask-app`

**Issue:** ALB health checks failing
- Ensure health check path is `/health`
- Verify port 80 is open in ECS security group
- Check task is running: `curl http://[task-private-ip]/health`

**Issue:** CodeBuild fails
- Verify privileged mode is enabled
- Check environment variables are set correctly
- Review CodeBuild logs in CloudWatch

**Issue:** Can't access application
- Get ALB DNS name (not IP address)
- Verify ALB security group allows inbound port 80
- Check target group has healthy targets

---

## 📋 Deliverable Checklist

- [ ] Update last name in app.py
- [ ] Push code to GitHub
- [ ] Complete all AWS setup steps
- [ ] Run pipeline with manual approval
- [ ] Collect all 8 required screenshots
- [ ] Include Dockerfile in Word doc
- [ ] Include app.py in Word doc
- [ ] Delete ALL AWS resources

---

Good luck with your assignment! 🚀
