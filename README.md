# EspoCRM on Kubernetes

Deploy [EspoCRM](https://www.espocrm.com/) on Kubernetes using Kustomize and Helm.

## Architecture

- **EspoCRM** -- Deployment with PersistentVolumeClaim, exposed as a NodePort service
- **MariaDB** -- StatefulSet via [groundhog2k/mariadb](https://groundhog2k.github.io/helm-charts/) Helm chart

## Prerequisites

- `kubectl`
- `kustomize`
- [direnv](https://direnv.net/) (optional)
- Access to a Kubernetes cluster

## Quick Start

### Local Development with Docker Compose

```bash
docker compose up -d
```

### Deploy to Kubernetes

```bash
cp /path/to/kubeconfig ./kubeconfig
direnv allow
kustomize build deploy/ | kubectl apply -f -
```

## Database Management (Makefile)

```bash
make backup                                                       # Create a backup
make restore RESTORE_FILE=backups/espocrm-20260206-120449.sql     # Restore a backup
make db-info                                                      # Show database info
```

## License

[GNU Affero General Public License v3.0](LICENSE)
