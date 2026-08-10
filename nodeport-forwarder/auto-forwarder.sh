#!/bin/bash
# Save as auto-forward.sh and run: bash auto-forward.sh

echo "Discovering NodePort services..."

# Kill existing kubectl port-forwards
pkill -f "kubectl port-forward" 2>/dev/null

kubectl get svc -A -o json | jq -r '
  .items[] | select(.spec.type=="NodePort") | . as $svc |
  .spec.ports[] | "\($svc.metadata.namespace) \($svc.metadata.name) \(.nodePort):\(.port)"
' | while read -r ns name ports; do
  echo "Forwarding $ns/$name -> localhost:$ports"
  kubectl port-forward -n "$ns" "svc/$name" "$ports" >/dev/null 2>&1 &
done

echo "All NodePorts are mapped dynamically to localhost!"
