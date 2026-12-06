## DevOps-Bootcamp-Project

Laman Ship (aplikasi), dashboard Grafana (monitoring).

## 3 Element utama

| # | Perkara | URL atau link |
|---|---|---|
| 1 | Ship | [https://web.korokk.com](https://web.korokk.com) |
| 2 | Dashboard Grafana untuk monitoring | [https://monitoring.korokk.com](https://monitoring.korokk.com) |
| 3 | Repo GitHub | [github.com/Kengkorok/devops-bootcamp-project](https://github.com/Kengkorok/devops-bootcamp-project) |
| 4 | Dokumentasi (Pages) | [https://docs.korokk.com](https://docs.korokk.com) |

> **Akaun penilai Grafana:** username `penilai` — kata laluan akan dihantar dalam LMS Infratify
>
> **Status semasa:** imej yang berjalan di web ialah `6b3312bdc18a` — dibina dan digelar oleh CI, bukan push manual.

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
| Ubahan kita | `app/ship.config.json` (**Korokk Merdeka**, Red, Interceptor, Phoenix) |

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
| 5. Selepas itu | CI | merge ke `main` → imej ditolak ECR → controller deploy sendiri |

Arahan penuh dengan nilai sebenar: [docs/runbook.md](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/docs/runbook.md).

## CI/CD

| Workflow | Picu | Apa ia buat |
|---|---|---|
| `Format` | PR ke `main` | `terraform fmt -check` + `terraform validate` |
| `Plan` | PR ke `main` | `terraform plan` baca-sahaja, komen ringkasan pada PR — wajib lulus sebelum merge |
| `Push imej ke ECR` | push ke `main` yang ubah `app/**` | bina imej, tolak dengan tag `<short-sha>` |
| `Deploy Ship` | selepas push ECR berjaya | SSM Run Command ke controller → `ansible-playbook` → smoke test domain |
| `Dokumentasi` | push ke `main` | bina `https://docs.korokk.com` daripada semua markdown |

Tiada access key disimpan di GitHub. Tiga role berasingan mempercayai token OIDC GitHub:

| Role | Boleh |
|---|---|
| `devops-ci-publisher` | push ke satu repositori ECR |
| `devops-ci-planner` | baca state + `Describe*`/`Get*` untuk `terraform plan` |
| `devops-ci-deployer` | `ssm:SendCommand` ke **satu** instance (controller), dokumen `AWS-RunShellScript` |

Ruleset `main-protected` (Active): merge hanya melalui PR dan status check `plan` mesti lulus.

Aliran penuh: ubah `app/` → PR → plan hijau → merge → imej ditolak ke ECR → controller jalankan playbook
dengan tag commit itu → `https://web.korokk.com` 200.

![Deploy melalui CI](docs/images/workflow-deploy.png)

Butiran dan bukti: [docs/evidence/bonus.md](https://github.com/Kengkorok/devops-bootcamp-project/blob/main/docs/evidence/bonus.md).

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
