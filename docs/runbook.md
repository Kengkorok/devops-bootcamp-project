# Runbook

## Semakan awal

```bash
aws sts get-caller-identity        
terraform version                  
docker version
session-manager-plugin --version
```

## Infrastruktur

```bash
cd terraform
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=project.tfplan
terraform apply project.tfplan
terraform output                   # catat web_eip, ID instance, private IP, ecr_url
```

Semak: S3 ada objek `final-project/terraform.tfstate`; Systems Manager → Fleet Manager ketiga-tiga node **Online**.

Jika node private Offline: semak instance profile → SSM agent → DNS → egress HTTPS → laluan NAT → IGW.

## Bina & push imej (server kerja)

```bash
REGION=ap-southeast-1
ECR=$(terraform -chdir=terraform output -raw ecr_url)
REGISTRY=${ECR%%/*}
TAG=$(git rev-parse --short=12 HEAD)

docker build --platform linux/amd64 -t "$ECR:$TAG" app
docker run -d --rm --name ship-test -p 8080:80 "$ECR:$TAG"
curl -fsS http://localhost:8080/ > /dev/null
docker stop ship-test

aws ecr get-login-password --region "$REGION" | \
  docker login --username AWS --password-stdin "$REGISTRY"
docker push "$ECR:$TAG"
```

Catat **image URI + digest + commit SHA** → [`evidence/configuration.md`](evidence/configuration.md).

## Controller

```bash
# melalui SSM
aws ssm start-session --target 
sudo -iu ubuntu

git clone https://github.com/Kengkorok/devops-bootcamp-project.git
cd devops-bootcamp-project/ansible

python3 -m venv ~/ansible-env && source ~/ansible-env/bin/activate
pip install ansible boto3 botocore
ansible-galaxy role install geerlingguy.docker
ansible-galaxy collection install amazon.aws community.docker prometheus.prometheus
```

### inventory.ini

```ini
[web]
web01 ansible_host=10.0.0.5 ansible_aws_ssm_instance_id=

[monitoring]
mon01 ansible_host=10.0.0.136 ansible_aws_ssm_instance_id=

[all:vars]
ansible_connection=amazon.aws.aws_ssm
ansible_aws_ssm_region=ap-southeast-1
ansible_aws_ssm_bucket_name=
```

```bash
ansible all -i inventory.ini -m ping          # dua-dua mesti pong
ansible-playbook -i inventory.ini site.yml    # jalankan DUA KALI
```

Kali kedua mesti `failed=0 unreachable=0 changed=0` → itulah bukti idempotensi.

## verify

| Semakan | Arahan / lokasi | Jangkaan |
|---|---|---|
| Ship hidup | `https://Belum-buat` | kapal 3D + nama kapal muncul |
| Container | `docker ps` pada web | image `…:GANTI-SHA` running |
| Metrics web | `curl -fsS http://10.0.0.5:9100/metrics` dari monitoring | ada `node_cpu_seconds_total` |
| Target Prometheus | `curl -fsS http://127.0.0.1:9090/api/v1/targets` | `10.0.0.5:9100` = **up** |
| Grafana | `https://monitoring.GANTI-DOMAIN` (akaun Viewer) | 3 panel bergerak, 15 minit |

## Pembersihan

```bash
cd terraform && terraform plan -destroy   # baca dulu, pastikan hanya resource projek
```
