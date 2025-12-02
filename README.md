# AWS ECS Fargate Deployment with Terraform
## Assignment 3 - Nana

Flask application containerized and deployed on AWS ECS Fargate using **Infrastructure as Code (Terraform)** with a complete CI/CD pipeline.

**GitHub Repository:** https://github.com/Nanaesi2020/ass3.git  
**ECR Repository:** `nana/assignment3` (276713243373.dkr.ecr.us-east-1.amazonaws.com/nana/assignment3)

---

## 📁 Project Structure
```
├── app.py                              # Flask web application
├── Dockerfile                          # Multi-stage container build
├── requirements.txt                    # Python dependencies
├── buildspec.yml                       # CodeBuild specification
├── taskdef.json                        # ECS task definition (reference)
├── terraform/                          # Infrastructure as Code
│   ├── main.tf                         # Provider configuration
│   ├── variables.tf                    # Input variables
│   ├── vpc.tf                          # VPC, subnets, NAT, IGW
│   ├── security_groups.tf              # ALB & ECS security groups
│   ├── alb.tf                          # Application Load Balancer
│   ├── ecs.tf                          # ECS cluster, service, tasks
│   ├── iam.tf                          # IAM roles for ECS & CI/CD
│   ├── pipeline.tf                     # CodePipeline & CodeBuild
│   └── outputs.tf                      # Output values
├── .github/workflows/                  # GitHub Actions (optional)
│   └── manual-build.yml                # Manual Docker build workflow
├── TERRAFORM_DEPLOYMENT_GUIDE.md       # Complete setup guide ⭐
├── QUICKSTART.md                       # 5-minute setup
├── AWS_SETUP_INSTRUCTIONS.md           # Manual setup (alternative)
└── README.md                           # This file
```

## 🚀 Quick Start

### Choose Your Deployment Method:

#### **Option 1: Terraform (RECOMMENDED - Automated)** ⭐
Complete infrastructure deployment with one command!

1. **Push to GitHub:**
   ```powershell
   git init
   git add .
   git commit -m "Initial commit"
   git remote add origin https://github.com/Nanaesi2020/ass3.git
   git push -u origin main
   ```

2. **Push initial image to ECR:**
   ```powershell
   docker build -t nana/assignment3 .
   aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 276713243373.dkr.ecr.us-east-1.amazonaws.com
   docker tag nana/assignment3:latest 276713243373.dkr.ecr.us-east-1.amazonaws.com/nana/assignment3:latest
   docker push 276713243373.dkr.ecr.us-east-1.amazonaws.com/nana/assignment3:latest
   ```

3. **Deploy with Terraform:**
   ```powershell
   cd terraform
   terraform init
   terraform apply
   ```

4. **Activate GitHub connection** (AWS Console → CodePipeline → Settings → Connections)

📖 **Full Guide:** See `TERRAFORM_DEPLOYMENT_GUIDE.md` for detailed instructions

---

#### **Option 2: Manual Setup (AWS Console)**
Step-by-step manual creation of all resources.

Open `AWS_SETUP_INSTRUCTIONS.md` and follow all steps in order.

## 🏗️ Architecture

```
GitHub Repo
    ↓
CodePipeline (Source → Approval → Build → Deploy)
    ↓
CodeBuild (builds Docker image with vulnerability scanning)
    ↓
Amazon ECR (stores container images)
    ↓
ECS Fargate (runs containers in private subnets)
    ↓
Application Load Balancer (public-facing, distributes traffic)
    ↓
Users
```

### Network Architecture:
- **VPC**: Custom VPC with CIDR 10.0.0.0/16
- **Public Subnets**: 2 subnets for ALB across 2 AZs
- **Private Subnets**: 2 subnets for ECS tasks across 2 AZs
- **Internet Gateway**: For ALB internet access
- **NAT Gateway**: For ECS tasks to pull images from ECR
- **Security Groups**: ALB SG (port 80 from internet) → ECS SG (port 80 from ALB only)

## 📦 What's Included

### app.py
- Flask web application with health check endpoint
- Beautiful UI showing container information
- Health endpoint for ALB target group
- Info endpoint for debugging

### Dockerfile
- Multi-stage build for optimized image size
- Non-root user for security
- Health check configuration
- Python 3.11 slim base image

### buildspec.yml
- Authenticates with ECR
- Builds Docker image
- Tags with commit hash and 'latest'
- Pushes to ECR
- Creates imagedefinitions.json for ECS deployment
- Enables automatic vulnerability scanning

### taskdef.json
- Fargate task configuration
- Resource allocation (0.25 vCPU, 0.5 GB memory)
- CloudWatch logging
- Health check configuration
- Environment variables

## 🔒 Security Features

- ✅ Container vulnerability scanning (ECR scan on push)
- ✅ Non-root container user
- ✅ Private subnets for ECS tasks
- ✅ Security groups with least privilege
- ✅ KMS encryption for ECR
- ✅ IAM roles with minimal permissions
- ✅ HTTPS for image pulls (ECR)

## 📊 High Availability & Auto-Scaling

- **Multi-AZ Deployment**: Tasks run across 2 availability zones
- **Auto-scaling**: Scales between 2-4 tasks based on CPU (70% target)
- **Load Balancing**: Application Load Balancer distributes traffic
- **Health Checks**: Automatic task replacement if unhealthy

## 🧪 Testing

### Test Locally:
```powershell
# Build image
docker build -t flask-app .

# Run container
docker run -p 80:80 flask-app

# Access application
# Open browser: http://localhost
```

### Test Health Endpoint:
```powershell
curl http://localhost/health
```

## 📝 Assignment Deliverables

1. ✅ Dockerfile (this file)
2. ✅ Python file (app.py)
3. ⏳ CodePipeline execution screenshot (4 stages)
4. ✅ buildspec.yml file
5. ⏳ ECR scanning evidence screenshot
6. ⏳ VPC, Subnets, ALB, Security Groups screenshots
7. ⏳ ECS Cluster, Service, Task screenshots
8. ⏳ Application running via ALB screenshot

(⏳ = requires manual AWS setup)

## 💡 Tips for Success

1. **Use consistent naming**: Prefix all resources with your last name
2. **Take screenshots as you go**: Don't wait until the end
3. **Test the pipeline**: Make a small code change and push to trigger it
4. **Check CloudWatch logs**: If tasks fail, logs are in `/ecs/flask-app`
5. **Verify target health**: In ALB target group, ensure targets are healthy
6. **Manual approval**: This is REQUIRED - screenshot the approval stage

## 🗑️ Cleanup

**CRITICAL**: Delete all resources after completing the assignment to avoid charges!

See the cleanup section in `AWS_SETUP_INSTRUCTIONS.md` for the correct deletion order.

## 🤔 Troubleshooting

### Tasks won't start:
- Check ECS task logs in CloudWatch
- Verify NAT Gateway configuration
- Check security group rules

### Health checks failing:
- Verify `/health` endpoint is accessible
- Check ECS security group allows port 80 from ALB
- Increase health check grace period

### Can't access application:
- Use ALB DNS name (not IP)
- Wait 5 minutes after service creation
- Check ALB security group allows inbound port 80

### CodeBuild fails:
- Enable privileged mode in CodeBuild
- Verify environment variables are set
- Check IAM role permissions

## 📚 Resources

- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [AWS CodePipeline Documentation](https://docs.aws.amazon.com/codepipeline/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Flask Documentation](https://flask.palletsprojects.com/)

## 📞 Need Help?

Review the detailed step-by-step guide in `AWS_SETUP_INSTRUCTIONS.md`

---

**Good luck with your assignment!** 🎓
