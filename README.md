# Terraform EKS ArgoCD Platform

Production-grade AWS EKS cluster deployment with ArgoCD GitOps, automated via GitHub Actions. Deploy and destroy entire Kubernetes infrastructure with a single PR comment.

## 🎯 Project Overview

This project demonstrates platform engineering skills by automating the complete lifecycle of a Kubernetes platform on AWS. The infrastructure is deployed using Terraform with a multi-layer architecture, includes ArgoCD for GitOps workflows, and features a comprehensive CI/CD pipeline through GitHub Actions.

**Key Achievement:** Deploy an entire EKS cluster with ArgoCD, load balancing, and sample applications using a single `/deploy all` command on a pull request.

## ✨ Features

### Infrastructure Automation
- **Comment-driven deployments**: Deploy/destroy infrastructure via PR comments
- **Layer-based architecture**: Independent networking, EKS, and application layers
- **Remote state management**: S3 backend with DynamoDB state locking

### Platform Components
- **AWS EKS Cluster** (v1.31) with managed node groups
- **ArgoCD** for GitOps continuous delivery
- **AWS Load Balancer Controller** with IRSA/OIDC
- **Ingress configuration** for ArgoCD and applications
- **Private networking** with NAT gateways for enhanced security

### CI/CD Workflows
- Plan, deploy, and destroy operations for individual or all layers
- Automated terraform validation and planning
- Built-in help documentation via `/help` command
- Comment-driven infrastructure management

## 🏗️ Architecture

### Infrastructure Layers

```
┌─────────────────────────────────────────────────────────┐
│                  Bootstrap Layer                         │
│  • S3 Bucket (Terraform state backend)                  │
│  • DynamoDB Table (state locking)                       │
│  • OIDC Provider for GitHub Actions                     │
│  • IAM Role for GitHub Actions                          │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│                     GitHub Actions                       │
│  (OIDC Authentication for AWS Access)                   │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│                  Networking Layer                        │
│  • VPC with public/private subnets                      │
│  • NAT Gateways                                          │
│  • Internet Gateway                                      │
│  • Route Tables & Security Groups                       │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│                    EKS Layer                             │
│  • EKS Cluster (1.31)                                   │
│  • Managed Node Group (t3.small)                        │
│  • AWS Load Balancer Controller (IRSA)                 │
│  • IAM Roles & Policies                                 │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│                Application Layer                         │
│  • ArgoCD Installation (via scripts)                    │
│  • ArgoCD Ingress (ALB)                                 │
│  • Admin credentials (SSM Parameter Store)              │
│  • Sample Nginx deployment                              │
│  • Nginx Ingress (ALB)                                  │
└─────────────────────────────────────────────────────────┘
```

### Technology Stack

| Component | Technology | Version |
|-----------|-----------|---------|
| Infrastructure as Code | Terraform | 1.14.3 |
| Container Orchestration | AWS EKS | 1.31 |
| GitOps | ArgoCD | Latest Stable |
| CI/CD | GitHub Actions | - |
| Cloud Provider | AWS | - |
| State Backend | S3 + DynamoDB | - |

## 📋 Repository Structure

```
.
├── .github/
│   └── workflows/          # GitHub Actions workflow definitions
│       ├── deploy-all.yml
│       ├── deploy-layer.yml
│       ├── destroy-all.yml
│       ├── destroy-layer.yml
│       ├── plan.yml
│       └── help.yml
├── bootstrap/              # Remote state & OIDC setup
│   ├── main.tf            # S3, DynamoDB, OIDC provider
│   ├── variables.tf
│   ├── outputs.tf
│   └── provider.tf
├── networking/             # VPC, subnets, NAT gateways
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── backend.tf
│   └── provider.tf
├── eks/                    # EKS cluster and node groups
│   ├── main.tf
│   ├── data.tf            # Data sources for remote state
│   ├── variables.tf
│   ├── outputs.tf
│   ├── backend.tf
│   └── provider.tf
└── application/            # ArgoCD & sample apps
    ├── scripts/            # ArgoCD installation scripts
    └── k8-manifests/       # Kubernetes manifests
        ├── argocd-ingress.yml
        └── nginx-*.yml
```

## 🚀 Getting Started

### Prerequisites

- **AWS Account** with appropriate permissions
- **GitHub Repository** with Actions enabled
- **Local Tools** (for testing):
  - Terraform 1.14.3+
  - kubectl
  - AWS CLI
- **Self-signed certificate** for ArgoCD ingress (update path in `application/k8-manifests/argocd-ingress.yml`)

### Initial Setup

1. **Deploy Bootstrap Layer First** (Manual - one time setup)
   ```bash
   cd bootstrap
   terraform init
   terraform apply
   ```
   This creates:
   - S3 bucket for remote state storage
   - DynamoDB table for state locking
   - OIDC provider for GitHub Actions
   - IAM role for GitHub Actions to assume

2. **Configure Backend for Other Layers**
   - Update backend configuration in networking, eks, and application layers
   - Reference the S3 bucket and DynamoDB table from bootstrap outputs

3. **Set GitHub Secrets**
   - AWS account ID
   - OIDC role ARN (from bootstrap outputs)
   - Any required environment variables

4. **Prepare SSL Certificate**
   - Generate self-signed certificate for ArgoCD
   - Update certificate path in `application/k8-manifests/argocd-ingress.yml`

### Deployment Workflow

The platform is deployed entirely through GitHub Actions via pull request comments:

#### 1. Plan Changes
```
/plan all              # Plan all layers
/plan <tf-layer>       # Plan specific layer(networking,eks)
```

#### 2. Deploy Infrastructure
```
/deploy all           # Deploy all layers sequentially
/deploy <layer>       # Deploy specific layer(networking,eks,argo)
```

The workflow will:
1. Run `terraform validate` and `terraform plan`
2. Post plan output to PR comments
3. Execute `terraform apply` upon approval comment

#### 3. Destroy Infrastructure
```
/destroy all          # Destroy all layers in reverse order
/destroy <layer>      # Destroy specific layer(networking,eks,argo)
```

#### 4. Get Help
```
/help                 # Display available commands
```

## 🔐 Security Features

- **OIDC Authentication**: GitHub Actions authenticates to AWS using OIDC (no long-lived credentials)
- **IRSA for AWS Load Balancer Controller**: Kubernetes service accounts use IAM roles
- **Private Subnets**: EKS nodes run in private subnets with NAT gateway egress
- **Secrets Management**: ArgoCD admin password stored in AWS Systems Manager Parameter Store
- **State Locking**: DynamoDB prevents concurrent Terraform operations

## 🔧 Key Technical Decisions

### Multi-Layer Architecture
Infrastructure is split into logical layers that can be deployed and managed independently:
- **Bootstrap**: Foundation for remote state and GitHub Actions authentication (deployed manually once, no backend.tf since it creates the backend)
- **Networking**: VPC and connectivity resources
- **EKS**: Kubernetes cluster dependent on networking
- **Application**: ArgoCD installation scripts and Kubernetes manifests (no Terraform, pure K8s)

This approach:
- Reduces blast radius of changes
- Allows independent updates to layers
- Simplifies troubleshooting
- Mirrors real-world enterprise patterns
- Separates concerns between infrastructure and platform tooling

### Comment-Driven Operations
Infrastructure changes are triggered via GitHub PR comments (`/deploy`, `/plan`, `/destroy`). This demonstrates:
- GitOps principles applied to infrastructure
- Code review integration with deployment workflow
- Clear audit trail of who requested what changes
- Simplified operations for team collaboration

### AWS Load Balancer Controller Integration
The AWS Load Balancer Controller manages ALBs for Kubernetes Ingress resources, with a key benefit for infrastructure lifecycle management:
- **Automatic cleanup**: When destroying infrastructure, the controller ensures ALBs created by Kubernetes are properly deleted
- **Prevents orphaned resources**: Without the controller, manually created ALBs would persist after cluster deletion, leading to abandoned AWS resources and unexpected costs
- **IRSA implementation**: Uses IAM Roles for Service Accounts (IRSA) via OIDC for secure, temporary AWS credentials
- **Declarative ingress management**: ALBs are defined as Kubernetes manifests, keeping all configuration in code

### Cost Optimization
- **t3.small instances**: Balance between functionality and cost
- **Single environment**: Focused demonstration rather than full multi-env setup
- **Efficient state management**: Separate state files per layer reduce lock contention

## 🎓 What I Learned

### Challenge: OIDC Authentication Migration
Initially used AWS CLI credentials, then migrated to OIDC authentication. This broke several downstream workflows and prevented local cluster access for debugging. 

**Resolution**: Updated all GitHub Actions workflows to use OIDC tokens, reconfigured kubeconfig generation, and improved error handling to catch auth issues earlier.

**Lesson**: Infrastructure authentication changes require careful planning and comprehensive testing across all integration points.

## 📊 Accessing the Platform

### ArgoCD UI
1. Retrieve the ArgoCD ingress URL from Terraform outputs
2. Get admin password:
   ```bash
   aws ssm get-parameter --name /eks-project/argo-password --with-decryption --query 'Parameter.Value' --output text
   ```
3. Access via browser and login with `admin` and the retrieved password

### Sample Application
- Nginx is deployed via ArgoCD using manifests in `application/k8-manifests/`
- Accessible through its own ALB ingress
- Demonstrates ArgoCD's ability to manage application deployments

## 🚧 Future Enhancements

- **Observability Stack**: Integrate Prometheus and Grafana for metrics and monitoring
- **Multi-Environment Support**: Extend to production, staging, and development environments
- **Advanced GitOps**: Implement App of Apps pattern for more complex application deployments
- **Autoscaling**: Configure Cluster Autoscaler and Horizontal Pod Autoscaler
- **Service Mesh**: Add Istio or Linkerd for advanced traffic management
- **Policy Enforcement**: Integrate OPA/Gatekeeper for governance

## 🛠️ Technologies Demonstrated

**Infrastructure as Code**
- Terraform resource provisioning
- Remote state management
- Layer-based architecture
- Output variable dependencies

**Kubernetes & Cloud Native**
- EKS cluster management
- Kubernetes Ingress with ALB
- IRSA/OIDC service account authentication
- GitOps with ArgoCD

**CI/CD & Automation**
- GitHub Actions workflows
- Comment-driven operations
- Automated validation and testing

**AWS Services**
- EKS (Elastic Kubernetes Service)
- VPC networking with NAT gateways
- Application Load Balancer
- Systems Manager Parameter Store
- S3 (state backend)
- DynamoDB (state locking)
- IAM (OIDC providers, roles, policies)

**DevOps Practices**
- GitOps workflow
- Infrastructure versioning
- Automated deployment pipelines
- Manual approval processes
- Cost-conscious architecture

## 📝 Usage Examples

### Complete Deployment Flow

1. Create a feature branch and open a pull request
2. Comment `/plan all` to review changes across all layers
3. Review plan output in PR comments
4. Comment `/deploy all` to trigger deployment
5. Monitor deployment progress in GitHub Actions
6. Access ArgoCD UI to verify installation
7. Deploy applications via ArgoCD

### Selective Layer Updates

```bash
# Update only networking
/plan networking
/deploy networking

# Update only EKS
/plan eks  
/deploy eks
```

### Clean Teardown

```bash
# Destroy everything in correct order
/destroy all
```

## 📄 License

This project is open source and available for educational and demonstration purposes.

## 🤝 Contributing

This is a portfolio project, but suggestions and feedback are welcome via issues.

---

**Built with ❤️ to demonstrate platform engineering capabilities**