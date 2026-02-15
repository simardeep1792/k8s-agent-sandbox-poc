#!/bin/bash

set -euo pipefail

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

test_chrome_sandbox() {
    log "Testing Chrome sandbox deployment..."
    
    if ! kubectl get sandbox chrome-sandbox &> /dev/null; then
        log "ERROR: Chrome sandbox not found"
        return 1
    fi
    
    log "Chrome sandbox exists"
    
    if ! kubectl wait --for=condition=Ready sandbox chrome-sandbox --timeout=60s; then
        log "ERROR: Chrome sandbox not ready"
        return 1
    fi
    
    log "Chrome sandbox is ready"
    
    if ! kubectl get service chrome-sandbox-service &> /dev/null; then
        log "ERROR: Chrome service not found"
        return 1
    fi
    
    log "Chrome service exists"
    
    log "Starting port-forward for Chrome debugging..."
    kubectl port-forward service/chrome-sandbox-service 9222:9222 &
    local pf_pid=$!
    
    sleep 5
    
    log "Testing Chrome debug endpoint..."
    if curl -s http://localhost:9222/json >/dev/null; then
        log "SUCCESS: Chrome debug endpoint is accessible"
        kill $pf_pid || true
        return 0
    else
        log "ERROR: Chrome debug endpoint not accessible"
        kill $pf_pid || true
        return 1
    fi
}

test_chrome_functionality() {
    log "Testing Chrome functionality..."
    
    kubectl port-forward service/chrome-sandbox-service 9222:9222 &
    local pf_pid=$!
    
    sleep 5
    
    local response
    response=$(curl -s http://localhost:9222/json || echo "")
    
    if [[ -n "$response" ]] && echo "$response" | grep -q "webSocketDebuggerUrl"; then
        log "SUCCESS: Chrome WebSocket debugger is available"
        kill $pf_pid || true
        return 0
    else
        log "ERROR: Chrome WebSocket debugger not available"
        kill $pf_pid || true
        return 1
    fi
}

main() {
    log "Starting Chrome sandbox tests..."
    
    if test_chrome_sandbox && test_chrome_functionality; then
        log "All Chrome tests passed!"
        return 0
    else
        log "Chrome tests failed!"
        return 1
    fi
}

main "$@"