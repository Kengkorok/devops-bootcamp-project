# Runbook

Arahan boleh diulang dari kosong. Nilai sebenar deployment 6 Disember 2026 ada dalam kurungan.

## Semakan awal

```bash
aws sts get-caller-identity          # akaun 643254130249
terraform version                    # ≥ 1.15 (perlu use_lockfile)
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
terraform output
```

Output penting: `web_eip` (52.77.88.137), `instance_ids` (web `i-0144168a40c41fc9e`,
controller `i-0cda92ea18fbe66ec`, monitoring `i-0fa900c290296d906`), `ecr_url`,
`ssm_transfer_bucket` (`devops-bootcamp-ssm-transfer-643254130249`).

Semak: S3 ada objek `final-project/terraform.tfstate`; Fleet Manager ketiga-tiga node **Online**.

Jika node private Offline: semak instance profile → SSM agent → DNS → egress HTTPS → laluan NAT → IGW.

## Bina & push imej

Dua jalan. **Jalan A** ialah yang dipakai sekarang (CI). Jalan B untuk kecemasan bila CI tak boleh dipakai.

### A. Melalui CI (disyorkan)

```bash
git switch -c app/ubah-sesuatu
# ubah fail dalam app/ …
git commit -am "app: ubah …" && git push -u origin app/ubah-sesuatu
gh pr create --fill            # Plan mesti hijau
gh pr merge --merge --delete-branch
```

Selepas merge: `Push imej ke ECR` → `Deploy Ship` → smoke test. Pantau:

```bash
gh run list --limit 3
bash docs/evidence/verify-deploy.sh     # commit main == tag dalam container
```

### B. Manual (server kerja)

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
aws ssm start-session --target i-0cda92ea18fbe66ec
sudo -iu ssm-user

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
web01 ansible_host=10.0.0.5 ansible_aws_ssm_instance_id=i-0144168a40c41fc9e

[monitoring]
mon01 ansible_host=10.0.0.136 ansible_aws_ssm_instance_id=i-0fa900c290296d906

[all:vars]
ansible_connection=amazon.aws.aws_ssm
ansible_aws_ssm_region=ap-southeast-1
ansible_aws_ssm_bucket_name=devops-bootcamp-ssm-transfer-643254130249
```

```bash
ansible all -i inventory.ini -m ping                  # dua-dua mesti pong
ansible-playbook -i inventory.ini site.yml            # jalankan DUA KALI
```

Kali kedua mesti `failed=0 unreachable=0 changed=0` → bukti idempotensi.

Deploy imej tertentu secara manual (rollback juga guna arahan ini):

```bash
ansible-playbook -i inventory.ini site.yml \
  -e ship_image=643254130249.dkr.ecr.ap-southeast-1.amazonaws.com/devops-bootcamp/final-project-kengkorok:<SHA>
```

## Semakan

| Semakan | Arahan / lokasi | Jangkaan |
|---|---|---|
| Ship hidup | `https://web.korokk.com` | kapal 3D + nama **Korokk Merdeka** |
| Container | `bash docs/evidence/verify-deploy.sh` | tag = commit `main` terkini |
| Metrics web | `curl -fsS http://10.0.0.5:9100/metrics` dari monitoring | ada `node_cpu_seconds_total` |
| Target Prometheus | `curl -fsS http://127.0.0.1:9090/api/v1/targets` | `10.0.0.5:9100` = **up** |
| Grafana | `https://monitoring.korokk.com` (akaun `penilai`) | 3 panel bergerak |
| Dokumentasi | `https://docs.korokk.com` | semua halaman 200 |

## Rollback

1. Dapatkan tag imej terakhir yang baik:

```bash
aws ecr describe-images --region ap-southeast-1 \
  --repository-name devops-bootcamp/final-project-kengkorok \
  --query 'sort_by(imageDetails,&imagePushedAt)[*].[imageTags[0],imagePushedAt]' --output table
```

2. Di controller, deploy tag itu secara manual:

```bash
cd ~/devops-bootcamp-project/ansible && source ~/ansible-env/bin/activate
ansible-playbook -i inventory.ini site.yml \
  -e ship_image=643254130249.dkr.ecr.ap-southeast-1.amazonaws.com/devops-bootcamp/final-project-kengkorok:<SHA-lama>
```

3. Sahkan `https://web.korokk.com` 200 dan nama kapal kembali seperti sebelumnya.

Nota: `workflow_dispatch` **bukan** jalan rollback — ia jalan pada hujung `main`, jadi ia deploy imej
terkini, bukan imej lama. Satu-satunya cara deploy SHA tertentu ialah `-e ship_image=…` seperti di atas.

## Pembersihan (selepas penilaian)

```bash
cd terraform
terraform plan -destroy      # BACA dulu: pastikan hanya resource projek, bukan bucket state kongsi
terraform destroy
```

Semak selepas destroy — perkara ini yang selalu tertinggal dan terus dicaj:

| Perkara | Arahan semakan |
|---|---|
| EC2 tamat | `aws ec2 describe-instances --filters Name=instance-state-name,Values=running --query 'Reservations[].Instances[].InstanceId'` |
| EIP dilepas | `aws ec2 describe-addresses --query 'Addresses[].[PublicIp,AssociationId]'` — association mesti `None` |
| NAT gateway hilang | `aws ec2 describe-nat-gateways --query 'NatGateways[?State!=`deleted`].[NatGatewayId,State]'` |
| ECR kosong | `aws ecr describe-repositories --query 'repositories[].repositoryName'` |
| Bucket state | kekal (dikongsi dengan latihan) — jangan padam |
| Budget | kekal sebagai jejak kos |

Selepas itu: tamatkan akaun penilai Grafana dan buang rekod DNS `web`/`monitoring`/`docs` jika domain tak digunakan lagi.
