# Django API on Kubernetes: a DevOps challenge, finished

[![CI](https://github.com/josuearango/DevsuDevOpsPython/actions/workflows/ci.yml/badge.svg)](https://github.com/josuearango/DevsuDevOpsPython/actions/workflows/ci.yml)

**A small Django API taken from source code to a tested Kubernetes deployment, with the infrastructure defined in Terraform.**

The company that set the challenge supplied the API. The container, manifests, pipeline and infrastructure are my work. In December 2025 it ran on a DigitalOcean cluster created with this Terraform code, which I later deleted to avoid the cost. In December 2026 I reviewed it as I would review a colleague's work, and fixed what I found.

**What it demonstrates:** secure containers, Kubernetes deployments without downtime, secrets kept out of git, infrastructure as code, and a pipeline that deploys to a real cluster and tests the result on every push.

## Architecture

```mermaid
flowchart LR
    U[Client] --> I[Ingress] --> S[Service]
    S --> P1[API pod]
    S --> P2[API pod]
    P1 --> DB[(PostgreSQL<br/>StatefulSet)]
    P2 --> DB
    J[Migration job] --> DB
    H[Autoscaler<br/>2 to 5 pods] -.-> P1
    H -.-> P2
```

## What the review changed

| Before | Now |
|---|---|
| Two replicas, each with its own SQLite file, so they returned different data | One PostgreSQL database, and a test that asks every replica |
| Django's development server, running as root | Gunicorn, a non-root user and a read-only file system |
| Secret key in a ConfigMap and a `.env` in git | Random secrets created in the cluster, and no default value |
| Every replica ran the migrations when it started | One migration job per release |
| Probes called the user list | Separate checks for "alive" and "ready to serve", so a database outage does not restart the pods |
| Autoscaler with no CPU requests, so it could not work | CPU and memory requests defined |
| The pipeline listed the pods and finished | The pipeline creates a user, reads it from each replica, restarts them and reads it again |

## Pipeline

1. **Test:** unit tests with at least 85% coverage, missing-migration check and dependency audit.
2. **Terraform:** format and validation.
3. **Deploy:** builds the image, starts a Kubernetes cluster with kind, deploys everything and runs [`scripts/smoke.sh`](scripts/smoke.sh).

Actions are pinned to a commit, and the workflow only has read access to the repository.

## Run it

On your computer:

```bash
pip install -r requirements.txt
cp .env.example .env              # set DJANGO_SECRET_KEY
python manage.py migrate
python manage.py runserver        # http://localhost:8000/api/users/
python manage.py test
```

On Kubernetes, with Docker, [kind](https://kind.sigs.k8s.io) and kubectl:

```bash
kind create cluster --name devsu
docker build -t devsu-python-app:local .
kind load docker-image devsu-python-app:local --name devsu
bash scripts/create-secret.sh
kubectl apply -k k8s
kubectl -n devsu-app rollout status deployment/devsu-python
bash scripts/smoke.sh
```

On DigitalOcean (this costs money):

```bash
export TF_VAR_do_token=<your token>
cd terraform && terraform init && terraform apply
```

## Evidence from the cloud deployment

Cluster created with Terraform:

![Terraform finishing the creation of the cluster](docs/images/terraform-apply.png)

Worker node and system pods:

![kubectl listing the node and pods](docs/images/cluster-nodes.png)

The API answering on its public address:

![API response in the browser](docs/images/public-endpoint.png)

## Limits

- PostgreSQL runs as a single pod with no backups. In production I would use a managed database.
- The API has no authentication, because it was outside the challenge.
- The Ingress needs the NGINX controller and has no TLS certificate.
- Terraform state is local. A team needs a shared, encrypted backend.

## License

The original API is © 2023 Devsu, all rights reserved, and is shared here only as part of the challenge.
