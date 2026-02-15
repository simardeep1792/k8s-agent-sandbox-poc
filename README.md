# Agent Sandbox

A production-ready Kubernetes deployment for testing AI agent functionality using isolated sandboxed environments. Deploy Chrome, VSCode, and LangChain agent containers with automated setup and management.

## Prerequisites

- Kubernetes cluster (GKE, minikube, or kind)
- kubectl configured and connected
- 15Gi+ available storage
- 4+ CPU cores and 8Gi+ memory recommended

## Quick Start

```bash
# 1. Install Agent Sandbox CRD and controller
./scripts/setup.sh

# 2. Deploy all sandbox environments
./scripts/deploy-all.sh

# 3. Verify deployments are working
./tests/test-chrome.sh
./tests/test-vscode.sh  
./tests/test-langchain.sh

# 4. Clean up resources when finished
./scripts/cleanup.sh
```

## Components

### Chrome Sandbox
- **Purpose**: Headless Chrome browser for web automation and testing
- **Features**: Remote debugging protocol, screenshot capture, DOM manipulation
- **Resources**: 2Gi memory, 1000m CPU
- **Access**: Port-forward on port 9222

### VSCode Sandbox  
- **Purpose**: Web-based IDE for code development and editing
- **Features**: Full VS Code experience, persistent workspace, extension support
- **Resources**: 4Gi memory, 2000m CPU, 10Gi storage
- **Access**: Port-forward on port 8080 (password: agent-sandbox-2024)

### LangChain Agent
- **Purpose**: AI-powered code generation and execution environment  
- **Features**: Python 3.13 runtime, Salesforce codegen-350M model, interactive shell
- **Resources**: 8Gi memory, 4000m CPU, 15Gi storage
- **Access**: Direct kubectl attach for terminal interaction

## Architecture

```
┌─────────────────────┐
│   GKE Cluster       │
│                     │
│ ┌─────────────────┐ │
│ │ Agent Sandbox   │ │
│ │ CRD Controller  │ │
│ └─────────────────┘ │
│                     │
│ ┌─────────────────┐ │
│ │ Chrome Sandbox  │ │
│ │ Port: 9222      │ │
│ └─────────────────┘ │
│                     │
│ ┌─────────────────┐ │
│ │ VSCode Sandbox  │ │
│ │ Port: 8080      │ │
│ └─────────────────┘ │
│                     │
│ ┌─────────────────┐ │
│ │ LangChain Agent │ │
│ │ Interactive     │ │
│ └─────────────────┘ │
└─────────────────────┘
```

## Usage

### Accessing Chrome Sandbox
```bash
# Forward Chrome remote debugging port
kubectl port-forward service/chrome-sandbox-service 9222:9222

# Open Chrome DevTools in your browser
open http://localhost:9222
```

### Accessing VSCode Sandbox  
```bash
# Forward VSCode web interface port
kubectl port-forward service/vscode-sandbox-service 8080:8080

# Open VSCode in your browser (password: agent-sandbox-2024)
open http://localhost:8080
```

### Accessing LangChain Agent
```bash
# Connect to interactive Python environment
kubectl attach -it sandbox/langchain-agent-sandbox
```

## Troubleshooting

### Check Deployment Status
```bash
# View all sandboxes
kubectl get sandbox

# Get detailed sandbox information
kubectl describe sandbox <sandbox-name>

# Check pod status
kubectl get pods -l app.kubernetes.io/name=agent-sandbox
```

### View Logs
```bash
# Chrome sandbox logs
kubectl logs -l component=chrome

# VSCode sandbox logs  
kubectl logs -l component=vscode

# LangChain agent logs
kubectl logs -l component=langchain
```

### Monitor Resources
```bash
# Check resource usage
kubectl top pods

# Check available storage
kubectl get pv,pvc
```

### Common Issues
- **Pod stuck in Pending**: Check available cluster resources and storage
- **CRD not found**: Run `./scripts/setup.sh` to install Agent Sandbox controller
- **Port forward fails**: Verify service is running with `kubectl get svc`
- **High memory usage**: LangChain agent requires 8Gi+ for model loading

## Cleanup

```bash
# Remove all sandbox deployments
./scripts/cleanup.sh

# Or manually remove specific components
kubectl delete sandbox chrome-sandbox vscode-sandbox langchain-agent-sandbox
```