# AWS Architecture Diagrams

Visual representations of the infrastructure created by Terraform.

---

## 🏗️ Complete Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────────┐
│                              INTERNET                                    │
└────────────────────────────────┬────────────────────────────────────────┘
                                 │
                                 ▼
                    ┌────────────────────────┐
                    │   Internet Gateway     │
                    │    (nana-igw)          │
                    └────────────────────────┘
                                 │
┌────────────────────────────────┴────────────────────────────────────────┐
│                          AWS Cloud (us-east-1)                           │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                  VPC: nana-ecs-vpc (10.0.0.0/16)                  │  │
│  │                                                                   │  │
│  │  ┌────────────────────────────────────────────────────────────┐  │  │
│  │  │              Public Subnets (Internet-facing)              │  │  │
│  │  │                                                            │  │  │
│  │  │  ┌──────────────────────────┬──────────────────────────┐  │  │  │
│  │  │  │   AZ: us-east-1a         │    AZ: us-east-1b        │  │  │  │
│  │  │  │   10.0.1.0/24            │    10.0.2.0/24           │  │  │  │
│  │  │  │                          │                          │  │  │  │
│  │  │  │  ┌────────────────────┐  │  ┌────────────────────┐  │  │  │  │
│  │  │  │  │  NAT Gateway       │  │  │                    │  │  │  │  │
│  │  │  │  │  (Elastic IP)      │  │  │                    │  │  │  │  │
│  │  │  │  └────────────────────┘  │  └────────────────────┘  │  │  │  │
│  │  │  └──────────────────────────┴──────────────────────────┘  │  │  │
│  │  │           ▲                                                │  │  │
│  │  │           │                                                │  │  │
│  │  │  ┌────────┴────────────────────────────────────────────┐  │  │  │
│  │  │  │     Application Load Balancer (nana-ecs-alb)        │  │  │  │
│  │  │  │     Security Group: Allow 80 from 0.0.0.0/0         │  │  │  │
│  │  │  │     DNS: nana-ecs-alb-xxx.us-east-1.elb.amazonaws.com│  │  │  │
│  │  │  └─────────────────────┬───────────────────────────────┘  │  │  │
│  │  └────────────────────────┼──────────────────────────────────┘  │  │
│  │                           │                                      │  │
│  │  ┌────────────────────────┴──────────────────────────────────┐  │  │
│  │  │            Private Subnets (No direct internet)           │  │  │
│  │  │                                                            │  │  │
│  │  │  ┌──────────────────────────┬──────────────────────────┐  │  │  │
│  │  │  │   AZ: us-east-1a         │    AZ: us-east-1b        │  │  │  │
│  │  │  │   10.0.10.0/24           │    10.0.11.0/24          │  │  │  │
│  │  │  │                          │                          │  │  │  │
│  │  │  │  ┌────────────────────┐  │  ┌────────────────────┐  │  │  │  │
│  │  │  │  │  ECS Task 1        │  │  │  ECS Task 2        │  │  │  │  │
│  │  │  │  │  (Fargate)         │  │  │  (Fargate)         │  │  │  │  │
│  │  │  │  │  ┌──────────────┐  │  │  │  ┌──────────────┐  │  │  │  │  │
│  │  │  │  │  │ Flask App    │  │  │  │  │ Flask App    │  │  │  │  │  │
│  │  │  │  │  │ Container    │  │  │  │  │ Container    │  │  │  │  │  │
│  │  │  │  │  │ Port 80      │  │  │  │  │ Port 80      │  │  │  │  │  │
│  │  │  │  │  └──────────────┘  │  │  │  └──────────────┘  │  │  │  │  │
│  │  │  │  │  IP: 10.0.10.123  │  │  │  IP: 10.0.11.87   │  │  │  │  │
│  │  │  │  │  SG: Allow 80 from│  │  │  SG: Allow 80 from│  │  │  │  │
│  │  │  │  │      ALB only     │  │  │      ALB only     │  │  │  │  │
│  │  │  │  └────────────────────┘  │  └────────────────────┘  │  │  │  │
│  │  │  └──────────────────────────┴──────────────────────────┘  │  │  │
│  │  │                             │                              │  │  │
│  │  │                             │ Internet via NAT Gateway     │  │  │
│  │  │                             ▼                              │  │  │
│  │  │  ┌────────────────────────────────────────────────────┐   │  │  │
│  │  │  │           VPC Endpoints (PrivateLink)              │   │  │  │
│  │  │  │  • ECR API  • ECR Docker  • S3  • CloudWatch Logs  │   │  │  │
│  │  │  └────────────────────────────────────────────────────┘   │  │  │
│  │  └────────────────────────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────┘

External AWS Services:
┌────────────────┐    ┌────────────────┐    ┌────────────────┐
│  Amazon ECR    │    │  CloudWatch    │    │  CodePipeline  │
│  nana/         │    │  Logs & Metrics│    │  CI/CD         │
│  assignment3   │    │  /ecs/nana-*   │    │  4 Stages      │
└────────────────┘    └────────────────┘    └────────────────┘
```

---

## 🔄 CI/CD Pipeline Flow

```
┌─────────────────────────────────────────────────────────────────────────┐
│                     CODEPIPELINE: nana-ecs-pipeline                     │
└─────────────────────────────────────────────────────────────────────────┘

STAGE 1: SOURCE
┌────────────────────────────────────────────┐
│  GitHub Repository                          │
│  https://github.com/Nanaesi2020/ass3      │
│  Branch: main                               │
│  ─────────────────────────────────────────  │
│  Trigger: Git Push                          │
│  Output: SourceArtifact (code.zip)          │
└──────────────────┬─────────────────────────┘
                   │
                   ▼
STAGE 2: APPROVAL (MANUAL) ⏸️
┌────────────────────────────────────────────┐
│  Manual Approval Required                   │
│  ─────────────────────────────────────────  │
│  SNS Notification → Email                   │
│  Reviewer clicks "Approve" in console       │
│  This stage is REQUIRED for deliverable    │
└──────────────────┬─────────────────────────┘
                   │
                   ▼
STAGE 3: BUILD
┌────────────────────────────────────────────┐
│  CodeBuild Project: nana-flask-build        │
│  ─────────────────────────────────────────  │
│  1. Pull code from S3                       │
│  2. Read buildspec.yml                      │
│  3. Login to ECR                            │
│  4. Build Docker image                      │
│  5. Tag: latest & commit-hash               │
│  6. Push to ECR                             │
│  7. Vulnerability Scan (automatic)          │
│  8. Create imagedefinitions.json            │
│  ─────────────────────────────────────────  │
│  Input: SourceArtifact                      │
│  Output: BuildArtifact                      │
│          (imagedefinitions.json)            │
└──────────────────┬─────────────────────────┘
                   │
                   ▼
STAGE 4: DEPLOY
┌────────────────────────────────────────────┐
│  ECS Deployment                             │
│  ─────────────────────────────────────────  │
│  1. Read imagedefinitions.json              │
│  2. Update ECS service                      │
│  3. Create new task revision                │
│  4. Rolling deployment:                     │
│     • Start new tasks (50% at a time)       │
│     • Wait for health checks                │
│     • Drain old tasks                       │
│     • Register new tasks with ALB           │
│  5. Monitor until stable                    │
│  ─────────────────────────────────────────  │
│  Result: Application updated!               │
└────────────────────────────────────────────┘

Monitoring:
┌────────────────────────────────────────────┐
│  CloudWatch Logs                            │
│  • /aws/codebuild/nana-flask-build          │
│  • /ecs/nana-flask-app                      │
│  • /aws/codepipeline/nana-ecs-pipeline      │
└────────────────────────────────────────────┘
```

---

## 🔒 Security Architecture

```
SECURITY LAYERS:

Layer 1: Network Security
┌─────────────────────────────────────────────────┐
│  Internet Gateway (IGW)                          │
│  • Public access point                           │
│  • Attached to VPC                               │
└─────────────────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────┐
│  Public Subnets                                  │
│  • ALB only (no compute resources)               │
│  • Route: 0.0.0.0/0 → IGW                        │
└─────────────────────────────────────────────────┘
                      │
                      ▼
Layer 2: Load Balancer Security
┌─────────────────────────────────────────────────┐
│  ALB Security Group (nana-alb-sg)                │
│  ┌────────────────────────────────────────────┐ │
│  │ Inbound:                                   │ │
│  │  • Port 80 from 0.0.0.0/0 (HTTP)           │ │
│  │  • Port 443 from 0.0.0.0/0 (HTTPS)         │ │
│  └────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────┐ │
│  │ Outbound:                                  │ │
│  │  • All traffic to ECS Security Group       │ │
│  └────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────┐
│  Private Subnets                                 │
│  • ECS tasks only                                │
│  • Route: 0.0.0.0/0 → NAT Gateway                │
│  • No direct internet access                     │
└─────────────────────────────────────────────────┘
                      │
                      ▼
Layer 3: Container Security
┌─────────────────────────────────────────────────┐
│  ECS Security Group (nana-ecs-sg)                │
│  ┌────────────────────────────────────────────┐ │
│  │ Inbound:                                   │ │
│  │  • Port 80 from ALB SG ONLY                │ │
│  │  • No direct internet access               │ │
│  └────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────┐ │
│  │ Outbound:                                  │ │
│  │  • HTTPS (443) to ECR, CloudWatch          │ │
│  │  • Via NAT Gateway or VPC Endpoints        │ │
│  └────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────┘
                      │
                      ▼
Layer 4: Container Runtime
┌─────────────────────────────────────────────────┐
│  Container Security                              │
│  • Non-root user (UID 1000)                      │
│  • Read-only root filesystem (optional)          │
│  • Minimal base image (Python 3.11-slim)         │
│  • Vulnerability scanning on push                │
│  • No SSH/shell access                           │
└─────────────────────────────────────────────────┘

Layer 5: IAM Security
┌─────────────────────────────────────────────────┐
│  IAM Roles with Least Privilege                  │
│  ┌────────────────────────────────────────────┐ │
│  │ ECS Task Execution Role:                   │ │
│  │  • Pull images from ECR                    │ │
│  │  • Write logs to CloudWatch                │ │
│  └────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────┐ │
│  │ ECS Task Role:                             │ │
│  │  • Application permissions only            │ │
│  └────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────┐ │
│  │ CodeBuild Role:                            │ │
│  │  • Build images, push to ECR               │ │
│  └────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────┐ │
│  │ CodePipeline Role:                         │ │
│  │  • Orchestrate pipeline stages             │ │
│  └────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────┘
```

---

## 📊 Traffic Flow Diagram

```
USER REQUEST FLOW:

1. User enters URL:
   http://nana-ecs-alb-xxx.us-east-1.elb.amazonaws.com

2. DNS Resolution:
   ┌──────────────┐
   │  Route 53    │ → Resolves ALB DNS to IP addresses
   │  (AWS DNS)   │    (one per AZ)
   └──────────────┘

3. Request hits ALB:
   ┌──────────────────────────────────────┐
   │  Application Load Balancer            │
   │  • Receives request on port 80        │
   │  • SSL termination (if HTTPS)         │
   │  • Selects target based on algorithm  │
   └──────────────────────────────────────┘
                    │
        ┌───────────┴───────────┐
        │                       │
        ▼                       ▼
   ┌─────────┐            ┌─────────┐
   │ Task 1  │            │ Task 2  │
   │ us-east │            │ us-east │
   │   -1a   │            │   -1b   │
   └─────────┘            └─────────┘

4. Target receives request:
   ┌──────────────────────────────────────┐
   │  ECS Task (Fargate)                   │
   │  • Security group checks              │
   │  • Flask app processes request        │
   │  • Generates response                 │
   └──────────────────────────────────────┘

5. Response flows back:
   Task → ALB → User's browser

HEALTH CHECK FLOW:

Every 30 seconds:
   ALB → GET /health → Task
   ┌──────────────────────────────┐
   │  Task responds:               │
   │  200 OK                       │
   │  {"status": "healthy"}        │
   └──────────────────────────────┘

If health check fails 3 times:
   • Task marked unhealthy
   • Removed from target group
   • New task launched automatically
   • Old task drained and terminated
```

---

## 🔄 Auto-Scaling Behavior

```
SCALING TRIGGERS:

CPU-Based Scaling:
┌────────────────────────────────────────────────┐
│  If Average CPU > 70% for 60 seconds:          │
│  → Scale OUT (add tasks)                       │
│  → Cooldown: 60 seconds                        │
│                                                │
│  If Average CPU < 70% for 300 seconds:         │
│  → Scale IN (remove tasks)                     │
│  → Cooldown: 300 seconds                       │
└────────────────────────────────────────────────┘

Memory-Based Scaling:
┌────────────────────────────────────────────────┐
│  If Average Memory > 80% for 60 seconds:       │
│  → Scale OUT (add tasks)                       │
│  → Cooldown: 60 seconds                        │
│                                                │
│  If Average Memory < 80% for 300 seconds:      │
│  → Scale IN (remove tasks)                     │
│  → Cooldown: 300 seconds                       │
└────────────────────────────────────────────────┘

SCALING LIMITS:
┌────────────────────────────────────────────────┐
│  Minimum tasks: 2                              │
│  Maximum tasks: 4                              │
│  Desired tasks: 2 (normal operation)           │
└────────────────────────────────────────────────┘

VISUAL REPRESENTATION:

Normal Load (2 tasks):
   AZ-1a: [Task 1]
   AZ-1b: [Task 2]

High Load (4 tasks):
   AZ-1a: [Task 1] [Task 3]
   AZ-1b: [Task 2] [Task 4]

Scaling Event:
   ┌──────────────────────────────────────┐
   │  1. CloudWatch detects high CPU      │
   │  2. Triggers scaling policy          │
   │  3. ECS launches new tasks           │
   │  4. Tasks pass health checks         │
   │  5. ALB adds to target group         │
   │  6. Traffic distributed to all tasks │
   └──────────────────────────────────────┘
```

---

## 💰 Cost Breakdown

```
MONTHLY COST ESTIMATES:

┌────────────────────────────────────────────────┐
│  VPC & Networking:                             │
│  • NAT Gateway: $32.40                         │
│  • Elastic IP: $0.00 (attached)                │
│  • Data transfer: ~$5-10                       │
│  ────────────────────────────────────────────  │
│  Subtotal: ~$37-42/month                       │
└────────────────────────────────────────────────┘

┌────────────────────────────────────────────────┐
│  Compute (ECS Fargate):                        │
│  • 2 tasks × 0.25 vCPU × $0.04048/hr           │
│  • 2 tasks × 0.5 GB × $0.004445/hr             │
│  • 730 hours/month                             │
│  ────────────────────────────────────────────  │
│  CPU: $59.10/month                             │
│  Memory: $6.49/month                           │
│  ────────────────────────────────────────────  │
│  Subtotal: ~$65.59/month                       │
└────────────────────────────────────────────────┘

┌────────────────────────────────────────────────┐
│  Load Balancing:                               │
│  • ALB: $16.20/month                           │
│  • LCU charges: ~$5-10/month (low traffic)     │
│  ────────────────────────────────────────────  │
│  Subtotal: ~$21-26/month                       │
└────────────────────────────────────────────────┘

┌────────────────────────────────────────────────┐
│  Storage & Logging:                            │
│  • ECR storage: ~$0.10/GB/month                │
│  • CloudWatch Logs: ~$0.50/GB/month            │
│  • S3 (CodePipeline): ~$0.50/month             │
│  ────────────────────────────────────────────  │
│  Subtotal: ~$2-5/month                         │
└────────────────────────────────────────────────┘

┌────────────────────────────────────────────────┐
│  CI/CD:                                        │
│  • CodePipeline: $1.00/month                   │
│  • CodeBuild: $0.005/min (pay per use)         │
│  ────────────────────────────────────────────  │
│  Subtotal: ~$1-3/month                         │
└────────────────────────────────────────────────┘

┌────────────────────────────────────────────────┐
│  TOTAL ESTIMATED COST:                         │
│  ~$127-143/month                               │
│                                                │
│  For assignment (1 week): ~$30-35              │
└────────────────────────────────────────────────┘

COST OPTIMIZATION TIPS:
✅ Use VPC Endpoints (saves NAT data charges)
✅ Delete resources after screenshots
✅ Use smallest Fargate size (0.25 vCPU)
✅ Short CloudWatch retention (7 days)
✅ Delete old ECR images
```

---

## 📈 Monitoring & Observability

```
MONITORING STACK:

CloudWatch Metrics:
┌────────────────────────────────────────────────┐
│  ECS Cluster Metrics:                          │
│  • CPUUtilization                              │
│  • MemoryUtilization                           │
│  • RunningTasksCount                           │
│  • DesiredTasksCount                           │
└────────────────────────────────────────────────┘

┌────────────────────────────────────────────────┐
│  ALB Metrics:                                  │
│  • RequestCount                                │
│  • TargetResponseTime                          │
│  • HealthyHostCount                            │
│  • UnHealthyHostCount                          │
│  • HTTPCode_Target_2XX_Count                   │
│  • HTTPCode_Target_5XX_Count                   │
└────────────────────────────────────────────────┘

CloudWatch Logs:
┌────────────────────────────────────────────────┐
│  Log Groups:                                   │
│  • /ecs/nana-flask-app                         │
│    └─ Container stdout/stderr                  │
│  • /aws/codebuild/nana-flask-build             │
│    └─ Build logs                               │
│  • /aws/codepipeline/nana-ecs-pipeline         │
│    └─ Pipeline execution logs                  │
└────────────────────────────────────────────────┘

Container Insights:
┌────────────────────────────────────────────────┐
│  Enhanced Monitoring:                          │
│  • Task-level metrics                          │
│  • Container-level metrics                     │
│  • Performance dashboards                      │
└────────────────────────────────────────────────┘

Query Logs:
aws logs tail /ecs/nana-flask-app --follow

Filter Errors:
aws logs filter-log-events \
  --log-group-name /ecs/nana-flask-app \
  --filter-pattern "ERROR"
```

---

## 🎯 Deliverable Mapping to Architecture

```
DELIVERABLE #1-2: Application Files
├── app.py (Flask application)
├── Dockerfile (Container definition)
└── requirements.txt (Dependencies)

DELIVERABLE #3: CI/CD Pipeline
├── GitHub → CodePipeline Source Stage
├── Manual Approval Stage ⭐
├── CodeBuild → Build Stage
└── ECS → Deploy Stage

DELIVERABLE #4: Build Configuration
└── buildspec.yml (CodeBuild instructions)

DELIVERABLE #5: Security Scanning
└── ECR → Automatic vulnerability scanning

DELIVERABLE #6: Network Architecture
├── VPC (10.0.0.0/16)
├── Public Subnets (10.0.1.0/24, 10.0.2.0/24)
├── Private Subnets (10.0.10.0/24, 10.0.11.0/24)
├── Internet Gateway
├── NAT Gateway
├── Route Tables
├── Security Groups (ALB, ECS)
├── Application Load Balancer
└── Target Group

DELIVERABLE #7: Container Platform
├── ECS Cluster (nana-ecs-cluster)
├── ECS Service (nana-flask-service)
├── Task Definition (nana-flask-app-task)
└── Running Tasks (2 minimum)

DELIVERABLE #8: Application Access
└── http://[ALB-DNS-NAME] → Load balanced access
```

---

**For more details, see:**
- `TERRAFORM_DEPLOYMENT_GUIDE.md` - Complete setup instructions
- `DELIVERABLE_8_GUIDE.md` - Screenshot guidance
- `PROJECT_SUMMARY.md` - All files overview
