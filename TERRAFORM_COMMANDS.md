# Terraform Commands Reference

Quick reference for all Terraform operations for this project.

---

## 🚀 Initial Setup

### **1. Initialize Terraform**
```powershell
cd terraform
terraform init
```

**What it does:**
- Downloads AWS provider plugin
- Initializes backend
- Creates `.terraform` directory

**When to run:**
- First time setting up
- After adding new providers
- After changing backend configuration

---

### **2. Validate Configuration**
```powershell
terraform validate
```

**What it does:**
- Checks syntax errors
- Validates configuration files
- Confirms references are correct

**Run this before `plan` or `apply`**

---

### **3. Format Code**
```powershell
terraform fmt -recursive
```

**What it does:**
- Auto-formats `.tf` files
- Ensures consistent style
- Fixes indentation

---

## 📋 Planning & Deployment

### **4. Preview Changes (Dry Run)**
```powershell
terraform plan
```

**What it shows:**
- Resources to be created (+)
- Resources to be modified (~)
- Resources to be destroyed (-)
- Total count of changes

**Output example:**
```
Plan: 45 to add, 0 to change, 0 to destroy.
```

**Advanced options:**
```powershell
# Save plan to file
terraform plan -out=tfplan

# Target specific resource
terraform plan -target=aws_ecs_cluster.main

# Show detailed changes
terraform plan -detailed-exitcode
```

---

### **5. Apply Changes (Deploy)**
```powershell
terraform apply
```

**What it does:**
- Shows plan again
- Waits for confirmation (type `yes`)
- Creates all resources
- Updates state file

**Auto-approve (skip confirmation):**
```powershell
terraform apply -auto-approve
```

**Apply saved plan:**
```powershell
terraform apply tfplan
```

**Target specific resource:**
```powershell
terraform apply -target=aws_ecs_service.app
```

---

### **6. Destroy Infrastructure**
```powershell
terraform destroy
```

**What it does:**
- Shows destruction plan
- Waits for confirmation (type `yes`)
- Deletes all resources
- Updates state file

**Auto-approve:**
```powershell
terraform destroy -auto-approve
```

**Destroy specific resource:**
```powershell
terraform destroy -target=aws_ecs_service.app
```

---

## 🔍 Inspection & Outputs

### **7. View Outputs**
```powershell
# Show all outputs
terraform output

# Show specific output
terraform output alb_url
terraform output ecs_cluster_name

# Get raw value (no quotes)
terraform output -raw alb_dns_name

# JSON format
terraform output -json
```

**Available outputs:**
```
alb_url                     - Application URL
alb_dns_name                - ALB DNS name
ecs_cluster_name            - ECS cluster name
ecs_service_name            - ECS service name
codepipeline_url            - Pipeline console URL
github_connection_arn       - GitHub connection ARN
cloudwatch_log_group        - Log group name
```

---

### **8. Show Current State**
```powershell
# Show all resources
terraform show

# Show specific resource
terraform show aws_ecs_cluster.main

# JSON output
terraform show -json
```

---

### **9. List Resources**
```powershell
# List all resources
terraform state list

# Filter by type
terraform state list | Select-String "aws_ecs"

# Count resources
terraform state list | Measure-Object -Line
```

**Example output:**
```
aws_vpc.main
aws_subnet.public[0]
aws_subnet.public[1]
aws_subnet.private[0]
aws_subnet.private[1]
aws_ecs_cluster.main
aws_ecs_service.app
...
```

---

### **10. Show Resource Details**
```powershell
# Show specific resource
terraform state show aws_ecs_cluster.main
terraform state show aws_lb.main
terraform state show aws_ecs_service.app
```

---

## 🔧 State Management

### **11. Refresh State**
```powershell
terraform refresh
```

**What it does:**
- Syncs state with real infrastructure
- Updates state file without making changes
- Useful after manual changes in console

---

### **12. Import Existing Resource**
```powershell
# Import ECR repository (if it already exists)
terraform import aws_ecr_repository.app nana/assignment3
```

**Syntax:**
```
terraform import [RESOURCE_TYPE].[NAME] [AWS_RESOURCE_ID]
```

---

### **13. Remove Resource from State**
```powershell
# Remove without destroying
terraform state rm aws_ecs_service.app
```

**Use case:** When you want Terraform to stop managing a resource

---

### **14. Move Resource**
```powershell
# Rename resource in state
terraform state mv aws_ecs_cluster.old aws_ecs_cluster.main
```

---

## 🐛 Troubleshooting

### **15. Enable Debug Logging**
```powershell
# Set debug level
$env:TF_LOG = "DEBUG"

# Run command with logging
terraform apply

# Disable debug
$env:TF_LOG = ""
```

**Log levels:**
- `TRACE` - Most verbose
- `DEBUG` - Debugging info
- `INFO` - General info
- `WARN` - Warnings only
- `ERROR` - Errors only

---

### **16. Save Logs to File**
```powershell
$env:TF_LOG = "DEBUG"
$env:TF_LOG_PATH = "terraform.log"
terraform apply
```

---

### **17. Force Unlock State**
```powershell
# If state is locked and you need to force unlock
terraform force-unlock [LOCK_ID]
```

**Use case:** When terraform crashes and leaves state locked

---

### **18. Taint Resource (Force Recreate)**
```powershell
# Mark resource to be destroyed and recreated
terraform taint aws_ecs_service.app

# Apply to recreate
terraform apply
```

**Untaint:**
```powershell
terraform untaint aws_ecs_service.app
```

---

### **19. Replace Specific Resource**
```powershell
# Destroy and recreate in one command (Terraform 0.15.2+)
terraform apply -replace=aws_ecs_service.app
```

---

## 📊 Useful Combinations

### **Deploy and Show URL**
```powershell
terraform apply -auto-approve; terraform output alb_url
```

---

### **Plan and Count Changes**
```powershell
terraform plan -detailed-exitcode
if ($LASTEXITCODE -eq 2) {
    Write-Host "Changes detected"
}
```

---

### **Export All Outputs to Variables**
```powershell
$outputs = terraform output -json | ConvertFrom-Json

$ALB_URL = $outputs.alb_url.value
$CLUSTER = $outputs.ecs_cluster_name.value

Write-Host "Application: $ALB_URL"
Write-Host "Cluster: $CLUSTER"
```

---

## 🔄 Update Workflow

### **Scenario 1: Update Task CPU/Memory**

1. Edit `terraform/variables.tf`:
   ```hcl
   variable "ecs_task_cpu" {
     default     = "512"  # Changed from 256
   }
   ```

2. Preview and apply:
   ```powershell
   terraform plan
   terraform apply
   ```

---

### **Scenario 2: Scale ECS Service**

1. Edit `terraform/variables.tf`:
   ```hcl
   variable "ecs_desired_count" {
     default     = 4  # Changed from 2
   }
   ```

2. Apply:
   ```powershell
   terraform apply -auto-approve
   ```

---

### **Scenario 3: Update Docker Image**

After pushing new image to ECR:

```powershell
# Force ECS to pull new image
terraform apply -replace=aws_ecs_service.app
```

Or use CodePipeline to trigger automatic deployment.

---

## 🧪 Testing & Validation

### **Verify Infrastructure After Deployment**
```powershell
# Get ALB URL
$ALB_URL = terraform output -raw alb_dns_name

# Test health endpoint
Invoke-WebRequest -Uri "http://$ALB_URL/health"

# Test main endpoint
Invoke-WebRequest -Uri "http://$ALB_URL/"

# Test load balancing (10 requests)
1..10 | ForEach-Object {
    $response = Invoke-WebRequest -Uri "http://$ALB_URL" -UseBasicParsing
    if ($response.Content -match 'Container Host: ([^<]+)') {
        Write-Host "Request $_: $($Matches[1])"
    }
}
```

---

### **Check Resource Status in AWS**
```powershell
# ECS service status
$CLUSTER = terraform output -raw ecs_cluster_name
$SERVICE = terraform output -raw ecs_service_name

aws ecs describe-services `
  --cluster $CLUSTER `
  --services $SERVICE `
  --region us-east-1 `
  --query 'services[0].{Status:status,DesiredCount:desiredCount,RunningCount:runningCount}' `
  --output table

# Load balancer target health
$TG_ARN = terraform output -raw target_group_arn

aws elbv2 describe-target-health `
  --target-group-arn $TG_ARN `
  --region us-east-1 `
  --query 'TargetHealthDescriptions[*].{Target:Target.Id,Port:Target.Port,Health:TargetHealth.State}' `
  --output table
```

---

## 🧹 Cleanup Helpers

### **List Resources Before Destroy**
```powershell
Write-Host "Resources to be destroyed:"
terraform state list | ForEach-Object { "  - $_" }

$confirm = Read-Host "Continue with destruction? (yes/no)"
if ($confirm -eq "yes") {
    terraform destroy
}
```

---

### **Destroy in Stages** (if full destroy fails)
```powershell
# 1. Destroy ECS service first
terraform destroy -target=aws_ecs_service.app -auto-approve

# 2. Destroy ECS cluster
terraform destroy -target=aws_ecs_cluster.main -auto-approve

# 3. Destroy load balancer
terraform destroy -target=aws_lb.main -auto-approve

# 4. Destroy networking
terraform destroy -target=aws_nat_gateway.main -auto-approve
terraform destroy -target=aws_vpc.main -auto-approve

# 5. Destroy everything else
terraform destroy -auto-approve
```

---

## 📈 Cost Estimation

### **Estimate Monthly Costs**
```powershell
# Install infracost (if not installed)
# https://www.infracost.io/docs/

infracost breakdown --path terraform/
```

**Major cost contributors:**
- NAT Gateway: ~$32/month
- ECS Fargate: ~$15/month (2 tasks)
- ALB: ~$16/month
- Data transfer: Variable

**Total estimated:** ~$65-80/month

---

## 🔐 Best Practices

### **Before `apply`:**
1. ✅ Run `terraform validate`
2. ✅ Run `terraform plan` and review
3. ✅ Ensure you have backups
4. ✅ Check you're in the correct directory

### **After `apply`:**
1. ✅ Verify outputs: `terraform output`
2. ✅ Test the application
3. ✅ Check AWS console for resources
4. ✅ Monitor CloudWatch logs

### **Before `destroy`:**
1. ⚠️ Take screenshots if needed
2. ⚠️ Export any data you need
3. ⚠️ Double-check you're destroying the right resources
4. ⚠️ Verify no production dependencies

---

## 📚 Quick Reference Card

```
COMMAND                          PURPOSE
────────────────────────────────────────────────────────
terraform init                   Initialize project
terraform validate               Check syntax
terraform fmt                    Format code
terraform plan                   Preview changes
terraform apply                  Deploy infrastructure
terraform destroy                Delete everything
terraform output                 Show outputs
terraform show                   Show current state
terraform state list             List all resources
terraform refresh                Sync state with AWS
terraform import                 Import existing resource
terraform taint                  Mark for recreation
$env:TF_LOG = "DEBUG"           Enable debug logging
```

---

## 🆘 Emergency Commands

### **Pipeline Stuck - Restart ECS Service:**
```powershell
terraform taint aws_ecs_service.app
terraform apply -auto-approve
```

### **State Corrupted - Recreate from AWS:**
```powershell
# Backup current state
Copy-Item terraform.tfstate terraform.tfstate.backup

# Re-import key resources
terraform import aws_vpc.main vpc-xxxxx
terraform import aws_ecs_cluster.main nana-ecs-cluster
# ... continue for other resources
```

### **Accidentally Destroyed - Recreate:**
```powershell
terraform apply -auto-approve
```

### **Need to Update Image NOW:**
```powershell
# Push new image to ECR first, then:
terraform apply -replace=aws_ecs_service.app -auto-approve
```

---

**For detailed explanations, see:** `TERRAFORM_DEPLOYMENT_GUIDE.md`
