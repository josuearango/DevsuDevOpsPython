#!/usr/bin/env bash
# Creates a user, then checks that every replica returns it, before and after a restart.
set -euo pipefail
ns=devsu-app

in_each_pod() { # python code that receives the response of /api/users/ as `users`
  local pods
  pods=$(kubectl -n $ns get pods -l app=devsu-python --field-selector=status.phase=Running \
    -o jsonpath='{range .items[?(@.status.containerStatuses[0].ready==true)]}{.metadata.name}{"\n"}{end}')
  test "$(echo "$pods" | wc -l)" -ge 2
  for pod in $pods; do
    kubectl -n $ns exec "$pod" -- python -c "
import json, urllib.request
users = json.load(urllib.request.urlopen('http://localhost:8000/api/users/'))
$1"
    echo "ok   $pod"
  done
}

kubectl -n $ns exec deploy/devsu-python -- python -c "
import json, urllib.request
request = urllib.request.Request('http://devsu-python/api/users/', json.dumps({'dni': '0987654321', 'name': 'Smoke test'}).encode(), {'Content-Type': 'application/json'})
assert urllib.request.urlopen(request).status == 201"
echo "ok   user created through the service"

in_each_pod "assert [u['dni'] for u in users] == ['0987654321'], users"

kubectl -n $ns rollout restart deployment/devsu-python
kubectl -n $ns rollout status deployment/devsu-python --timeout=180s
kubectl -n $ns wait --for=delete pod -l app=devsu-python --field-selector=status.phase=Failed --timeout=5s 2>/dev/null || true
in_each_pod "assert len(users) == 1, users"

echo "Containers run without root:"
test "$(kubectl -n $ns exec deploy/devsu-python -- id -u)" = 10001 && echo "ok   uid 10001"
