#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

check_prerequisites() {
    log "Checking prerequisites..."
    
    if ! command -v kubectl &> /dev/null; then
        log "ERROR: kubectl is not installed or not in PATH"
        exit 1
    fi
    
    if ! kubectl cluster-info &> /dev/null; then
        log "ERROR: Cannot connect to Kubernetes cluster"
        exit 1
    fi
    
    log "Prerequisites check passed"
}

install_agent_sandbox() {
    log "Installing Agent Sandbox CRD..."
    
    if kubectl get crd sandboxes.agents.x-k8s.io &> /dev/null; then
        log "Agent Sandbox CRD already exists"
    else
        export VERSION="v0.1.0"
        kubectl apply -f "https://github.com/kubernetes-sigs/agent-sandbox/releases/download/${VERSION}/manifest.yaml"
        log "Agent Sandbox CRD installed"
    fi
    
    log "Waiting for controller to be ready..."
    kubectl wait --for=condition=ready pod -l app=agent-sandbox-controller -n agent-sandbox-system --timeout=300s
    
    log "Agent Sandbox installation completed"
}

main() {
    log "Starting Agent Sandbox POC setup..."
    
    check_prerequisites
    install_agent_sandbox
    
    log "Setup completed successfully!"
    log "You can now deploy sandboxes using the deploy-all.sh script"
}

main "$@"