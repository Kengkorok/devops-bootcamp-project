## DevOps-Bootcamp-Project

Laman Ship (aplikasi), dashboard Grafana (monitoring).

## 3 Element utama

| # | Perkara | URL atau link |
|---|---|---|
| 1 | Ship | [https://web.korokk.com](https://web.korokk.com) |
| 2 | Dashboard Grafana untuk monitoring | [https://monitoring.korokk.com](https://monitoring.korokk.com) |
| 3 | Repo GitHub | [github.com/Kengkorok/devops-bootcamp-project](https://github.com/Kengkorok/devops-bootcamp-project) |

> **Akaun penilai Grafana:** username `penilai` — kata laluan akan dihantar dalam LMS Infratify
>
> **Status semasa:** deployment yang diuji pada `6 Disember 2026` ialah commit `e6d09a4`.

![Seni bina projek](docs/images/architecture.png)

## Kandungan repo

| Laluan | Isi |
|---|---|
| [`terraform/`](https://github.com/Kengkorok/devops-bootcamp-project/tree/main/terraform) | VPC, subnet, NAT, EIP, 3× EC2, IAM/SSM, ECR — state di S3 |
| [`ansible/`](https://github.com/Kengkorok/devops-bootcamp-project/tree/main/ansible) | Docker, deploy Ship, node_exporter, Prometheus + Dashboard Grafana (JSON) |
| [`app/`](https://github.com/Kengkorok/devops-bootcamp-project/tree/main/app) | Kod app Ship, Dockerfile (imej di ECR) |
| [`docs/architecture.md`](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/docs/architecture.md) | Seni bina dan rajah laluan rangkaian |
| [`docs/runbook.md`](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/docs/runbook.md) | Arahan boleh diulang dari kosong |
| [`docs/evidence/`](https://github.com/Kengkorok/devops-bootcamp-project/tree/main/docs/evidence) | Bukti bergambar ikut seksyen rubrik |

## Kod aplikasi Ship

| Perkara | Nilai |
|---|---|
| Sumber | [Infratify/ship](https://github.com/Infratify/ship) |
| Commit upstream | [`b7943d6f76ff390641b84000331a6b8b0c35335f`](https://github.com/Infratify/ship/commit/b7943d6f76ff390641b84000331a6b8b0c35335f) |
| Cara diambil | `git archive HEAD` → extract ke `app/` (bukan submodule, bukan clone bersarang) |
| Semakan | `diff -r --exclude=.git <ship-checkout> app/` → tiada beza |
| Kredit 3D | [`app/CREDITS.md`](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/app/CREDITS.md) — 4 model oleh Quaternius, CC0 1.0 |
| Ubahan kita | `app/ship.config.json` (Korokk Ship, Red, Interceptor, Phoenix) |

Semak semula provenance pada bila-bila masa:

```bash
git clone https://github.com/Infratify/ship.git /tmp/ship-check
git -C /tmp/ship-check checkout b7943d6f76ff390641b84000331a6b8b0c35335f
diff -r --exclude=.git /tmp/ship-check app/
```

## Seni bina ringkas

```
Internet
   │  HTTPS (Cloudflare, proxy)
   ▼
┌──────────────────────── VPC devops-vpc 10.0.0.0/24 ────────────────────────┐
│  public 10.0.0.0/25                │  private 10.0.0.128/25                │
│  IGW → devops-public-route         │  NAT → devops-private-route           │
│   ├─ web       10.0.0.5  + EIP     │   ├─ controller 10.0.0.135 (SSM)      │
│   └─ devops-ngw + EIP              │   └─ monitoring 10.0.0.136 (Grafana)  │
│                                    │        ▲ cloudflared tunnel           │
└────────────────────────────────────┴───────────────────────────────────────┘
```

![Route table dalam devops-vpc](docs/images/route-tables.png)

Rajah penuh + tangkapan association route table: [docs/architecture.md](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/docs/architecture.md).

## Prasyarat

- AWS akaun kelas, profil dengan akses Terraform + ECR + SSM.
- Terraform ≥ 1.15 (perlu `use_lockfile`), AWS CLI v2, Docker, `session-manager-plugin`.
- Zon DNS sendiri di Cloudflare (untuk `web.` dan `monitoring.`).
- Ansible 2.16+, collection `amazon.aws`, `community.docker`, `prometheus.prometheus`; role `geerlingguy.docker`.

## Langkah deploy

| Langkah | Mesin | Arahan |
|---|---|---|
| 1. Backend, rangkaian, EC2, ECR | server kerja | `terraform init && terraform apply` |
| 2. Bina & push imej | server kerja | `docker build … app && docker push` |
| 3. Konfigurasi | controller (SSM) | `ansible-playbook -i inventory.ini site.yml` |
| 4. Sahkan | pelayar peribadi | web + Grafana + `up{job="web"}` |

Arahan penuh dengan nilai sebenar: [docs/runbook.md](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/docs/runbook.md).

## Bukti

Ship hidup melalui domain sendiri:

![Web korokk](docs/images/web-live.png)

Dashboard Grafana (CPU, RAM, disk web server) melalui Cloudflare Tunnel — monitoring tiada public IP:

![Dashboard Grafana](docs/images/grafana-dashboard.png)

Playbook dijalankan dua kali, `changed=0` pada kedua-dua host:

![Recap ansible](docs/images/ansible-recap-2.png)

## Indeks dokumentasi

- [Seni bina & rangkaian](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/docs/architecture.md)
- [Runbook](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/docs/runbook.md)
- Bukti: [Infrastruktur](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/docs/evidence/infrastructure.md) · [Konfigurasi](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/docs/evidence/configuration.md) · [Pemantauan](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/docs/evidence/monitoring.md) · [Domain & akses](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/docs/evidence/domain-access.md) · [Bonus](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/docs/evidence/bonus.md)

## Pembersihan

Selepas penilaian disahkan selesai: `terraform plan -destroy` (semak hanya resource projek terlibat, bukan bucket state kongsi), kemudian buang EIP/NAT dan tamatkan akses akaun penilai.
