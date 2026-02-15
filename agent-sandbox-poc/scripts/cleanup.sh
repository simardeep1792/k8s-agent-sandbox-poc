#!/bin/bash

set -euo pipefail

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

cleanup_sandboxes() {
    log "Cleaning up sandboxes..."
    
    local sandboxes=("chrome-sandbox" "vscode-sandbox" "langchain-agent-sandbox")
    
    for sandbox in "${sandboxes[@]}"; do
        if kubectl get sandbox "$sandbox" &> /dev/null; then
            log "Deleting sandbox: $sandbox"
            kubectl delete sandbox "$sandbox"
        else
            log "Sandbox $sandbox not found, skipping"
        fi
    done
}

cleanup_configmaps() {
    log "Cleaning up ConfigMaps..."
    
    local configmaps=("langchain-init-script" "langchain-agent-code")
    
    for cm in "${configmaps[@]}"; do
        if kubectl get configmap "$cm" &> /dev/null; then
            log "Deleting ConfigMap: $cm"
            kubectl delete configmap "$cm"
        else
            log "ConfigMap $cm not found, skipping"
        fi
    done
}

cleanup_services() {
    log "Cleaning up services..."
    
    local services=("chrome-sandbox-service" "vscode-sandbox-service")
    
    for service in "${services[@]}"; do
        if kubectl get service "$service" &> /dev/null; then
            log "Deleting service: $service"
            kubectl delete service "$service"
        else
            log "Service $service not found, skipping"
        fi
    done
}

cleanup_pvcs() {
    log "Cleaning up PVCs (this may take a moment)..."
    
    kubectl delete pvc -l app.kubernetes.io/part-of=agent-sandbox-poc || true
    
    log "Waiting for PVC cleanup to complete..."
    sleep 10
}

uninstall_agent_sandbox() {
    read -p "Do you want to uninstall the Agent Sandbox CRD completely? This will affect other sandboxes too. [y/N]: " -r
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        log "Uninstalling Agent Sandbox CRD..."
        export VERSION="v0.1.0"
        kubectl delete -f "https://github.com/kubernetes-sigs/agent-sandbox/releases/download/${VERSION}/manifest.yaml" || true
        log "Agent Sandbox CRD uninstalled"
    else
        log "Keeping Agent Sandbox CRD installed"
    fi
}

main() {
    log "Starting Agent Sandbox POC cleanup..."
    
    cleanup_sandboxes
    cleanup_configmaps
    cleanup_services
    cleanup_pvcs
    
    echo
    uninstall_agent_sandbox
    
    log "Cleanup completed!"
    log "All POC resources have been removed from the cluster"
}

main "$@"