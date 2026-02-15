#!/bin/bash

set -euo pipefail

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

test_vscode_sandbox() {
    log "Testing VSCode sandbox deployment..."
    
    if ! kubectl get sandbox vscode-sandbox &> /dev/null; then
        log "ERROR: VSCode sandbox not found"
        return 1
    fi
    
    log "VSCode sandbox exists"
    
    if ! kubectl wait --for=condition=Ready sandbox vscode-sandbox --timeout=60s; then
        log "ERROR: VSCode sandbox not ready"
        return 1
    fi
    
    log "VSCode sandbox is ready"
    
    if ! kubectl get service vscode-sandbox-service &> /dev/null; then
        log "ERROR: VSCode service not found"
        return 1
    fi
    
    log "VSCode service exists"
    
    return 0
}

test_vscode_accessibility() {
    log "Testing VSCode accessibility..."
    
    kubectl port-forward service/vscode-sandbox-service 8080:8080 &
    local pf_pid=$!
    
    sleep 10
    
    log "Testing VSCode web interface..."
    local response
    response=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080 || echo "000")
    
    if [[ "$response" == "200" ]]; then
        log "SUCCESS: VSCode web interface is accessible"
        kill $pf_pid || true
        return 0
    else
        log "ERROR: VSCode web interface not accessible (HTTP $response)"
        kill $pf_pid || true
        return 1
    fi
}

test_workspace_setup() {
    log "Testing workspace setup..."
    
    local pod_name
    pod_name=$(kubectl get pods -l component=vscode -o jsonpath='{.items[0].metadata.name}' 2>/dev/null || echo "")
    
    if [[ -z "$pod_name" ]]; then
        log "ERROR: VSCode pod not found"
        return 1
    fi
    
    if kubectl exec "$pod_name" -- test -f /workspace/README.md; then
        log "SUCCESS: Workspace is properly initialized"
        return 0
    else
        log "ERROR: Workspace initialization failed"
        return 1
    fi
}

main() {
    log "Starting VSCode sandbox tests..."
    
    if test_vscode_sandbox && test_vscode_accessibility && test_workspace_setup; then
        log "All VSCode tests passed!"
        return 0
    else
        log "VSCode tests failed!"
        return 1
    fi
}

main "$@"