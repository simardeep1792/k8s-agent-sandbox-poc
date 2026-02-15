# Agent Sandbox POC

Production-ready Kubernetes manifests and automation scripts for testing Agent Sandbox functionality on GKE.

## Quick Start

```bash
# Setup Agent Sandbox CRD
./scripts/setup.sh

# Deploy all sandboxes
./scripts/deploy-all.sh

# Test deployments
./tests/test-chrome.sh
./tests/test-vscode.sh  
./tests/test-langchain.sh

# Cleanup when done
./scripts/cleanup.sh
```

## Components

### Chrome Sandbox
- Headless Chrome with remote debugging
- Screenshot capture capabilities
- Access via port-forward on port 9222

### VSCode Sandbox  
- Code-server web IDE
- Persistent workspace storage
- Pre-configured with development tools
- Access via port-forward on port 8080

### LangChain Agent
- Python 3.13 execution environment
- Salesforce codegen-350M model
- Automated code generation and correction
- Interactive terminal access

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

## Access Methods

### Chrome
```bash
kubectl port-forward service/chrome-sandbox-service 9222:9222
# Open http://localhost:9222 for DevTools
```

### VSCode  
```bash
kubectl port-forward service/vscode-sandbox-service 8080:8080
# Open http://localhost:8080 (password: agent-sandbox-2024)
```

### LangChain Agent
```bash
kubectl attach -it sandbox/langchain-agent-sandbox
```

## Resource Requirements

- Chrome: 2Gi memory, 1000m CPU
- VSCode: 4Gi memory, 2000m CPU  
- LangChain: 8Gi memory, 4000m CPU
- Storage: 35Gi total persistent volumes

## Troubleshooting

Check sandbox status:
```bash
kubectl get sandbox
kubectl describe sandbox <name>
```

View logs:
```bash
kubectl logs -l component=<chrome|vscode|langchain>
```

Monitor resources:
```bash
kubectl top pods
```