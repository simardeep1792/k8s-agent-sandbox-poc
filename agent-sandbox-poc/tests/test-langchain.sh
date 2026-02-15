#!/bin/bash

set -euo pipefail

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

test_langchain_sandbox() {
    log "Testing LangChain sandbox deployment..."
    
    if ! kubectl get sandbox langchain-agent-sandbox &> /dev/null; then
        log "ERROR: LangChain sandbox not found"
        return 1
    fi
    
    log "LangChain sandbox exists"
    
    if ! kubectl wait --for=condition=Ready sandbox langchain-agent-sandbox --timeout=300s; then
        log "ERROR: LangChain sandbox not ready within timeout"
        return 1
    fi
    
    log "LangChain sandbox is ready"
    
    return 0
}

test_model_cache() {
    log "Testing model cache setup..."
    
    local pod_name
    pod_name=$(kubectl get pods -l component=langchain -o jsonpath='{.items[0].metadata.name}' 2>/dev/null || echo "")
    
    if [[ -z "$pod_name" ]]; then
        log "ERROR: LangChain pod not found"
        return 1
    fi
    
    if kubectl exec "$pod_name" -- test -d /models; then
        log "SUCCESS: Model cache directory exists"
    else
        log "ERROR: Model cache directory not found"
        return 1
    fi
    
    if kubectl exec "$pod_name" -- find /models -name "*.json" | head -1 | grep -q "."; then
        log "SUCCESS: Model files found in cache"
        return 0
    else
        log "WARNING: Model files not found in cache (may still be downloading)"
        return 0
    fi
}

test_python_environment() {
    log "Testing Python environment..."
    
    local pod_name
    pod_name=$(kubectl get pods -l component=langchain -o jsonpath='{.items[0].metadata.name}' 2>/dev/null || echo "")
    
    if [[ -z "$pod_name" ]]; then
        log "ERROR: LangChain pod not found"
        return 1
    fi
    
    if kubectl exec "$pod_name" -- python3 --version; then
        log "SUCCESS: Python 3 is available"
    else
        log "ERROR: Python 3 not available"
        return 1
    fi
    
    if kubectl exec "$pod_name" -- python3 -c "import transformers; print('Transformers imported successfully')"; then
        log "SUCCESS: Transformers library is available"
        return 0
    else
        log "ERROR: Transformers library not available"
        return 1
    fi
}

test_workspace() {
    log "Testing workspace setup..."
    
    local pod_name
    pod_name=$(kubectl get pods -l component=langchain -o jsonpath='{.items[0].metadata.name}' 2>/dev/null || echo "")
    
    if [[ -z "$pod_name" ]]; then
        log "ERROR: LangChain pod not found"
        return 1
    fi
    
    if kubectl exec "$pod_name" -- test -d /workspace; then
        log "SUCCESS: Workspace directory exists"
        return 0
    else
        log "ERROR: Workspace directory not found"
        return 1
    fi
}

show_agent_info() {
    log "Agent connection information:"
    echo
    echo "To connect to the LangChain agent:"
    echo "  kubectl attach -it sandbox/langchain-agent-sandbox"
    echo
    echo "To check agent logs:"
    echo "  kubectl logs -l component=langchain"
    echo
}

main() {
    log "Starting LangChain sandbox tests..."
    
    if test_langchain_sandbox && test_model_cache && test_python_environment && test_workspace; then
        log "All LangChain tests passed!"
        show_agent_info
        return 0
    else
        log "LangChain tests failed!"
        return 1
    fi
}

main "$@"