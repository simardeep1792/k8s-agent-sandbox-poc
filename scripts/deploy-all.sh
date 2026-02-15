#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
MANIFESTS_DIR="$PROJECT_DIR/manifests"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

deploy_component() {
    local component=$1
    local manifest_dir="$MANIFESTS_DIR/$component"
    
    log "Deploying $component..."
    
    if [[ ! -d "$manifest_dir" ]]; then
        log "ERROR: Manifest directory $manifest_dir not found"
        return 1
    fi
    
    kubectl apply -f "$manifest_dir/"
    
    log "$component deployment initiated"
}

wait_for_sandbox() {
    local sandbox_name=$1
    local timeout=${2:-300}
    
    log "Waiting for sandbox $sandbox_name to be ready..."
    
    if kubectl wait --for=condition=Ready sandbox "$sandbox_name" --timeout="${timeout}s"; then
        log "Sandbox $sandbox_name is ready"
        return 0
    else
        log "ERROR: Sandbox $sandbox_name failed to become ready within ${timeout}s"
        return 1
    fi
}

show_access_info() {
    log "Deployment completed. Access information:"
    echo
    echo "Chrome Sandbox:"
    echo "  kubectl port-forward service/chrome-sandbox-service 9222:9222"
    echo "  Access Chrome DevTools at: http://localhost:9222"
    echo
    echo "VSCode Sandbox:"
    echo "  kubectl port-forward service/vscode-sandbox-service 8080:8080"
    echo "  Access VSCode at: http://localhost:8080"
    echo "  Password: agent-sandbox-2024"
    echo
    echo "LangChain Agent:"
    echo "  kubectl attach -it sandbox/langchain-agent-sandbox"
    echo
    echo "Check status with:"
    echo "  kubectl get sandbox"
}

main() {
    log "Starting Agent Sandbox POC deployment..."
    
    local components=("chrome-sandbox" "vscode-sandbox" "langchain-agent")
    local failed_components=()
    
    for component in "${components[@]}"; do
        if ! deploy_component "$component"; then
            failed_components+=("$component")
            log "WARNING: Failed to deploy $component"
        fi
    done
    
    if [[ ${#failed_components[@]} -gt 0 ]]; then
        log "ERROR: Failed to deploy components: ${failed_components[*]}"
        exit 1
    fi
    
    log "All components deployed. Waiting for sandboxes to be ready..."
    
    local sandboxes=("chrome-sandbox" "vscode-sandbox" "langchain-agent-sandbox")
    for sandbox in "${sandboxes[@]}"; do
        wait_for_sandbox "$sandbox" || {
            log "ERROR: Sandbox $sandbox is not ready"
            exit 1
        }
    done
    
    show_access_info
    log "Deployment completed successfully!"
}

main "$@"