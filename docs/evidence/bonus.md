# Bonus (max +22)


| Bonus | Mata | Status | Bukti |
|---|---|---|---|
| Format kod (`terraform fmt -check`) | +2 | Belum | PR merah + run hijau |
| Plan gate pada PR | +3 | Belum | Merge disekat + run berjaya |
| Pages domain sendiri (`docs.…`) | +2 | Belum | URL + Enforce HTTPS |
| CI push ke ECR | +3 | Belum | Workflow run + digest sepadan ECR |
| CI deploy ke web (SSM Run Command) | +4 | Belum | Nama kapal baru live + tag dalam `docker inspect` |
| Ansible tanpa 22 | +3 | Belum | Recap + ingress kedua SG tanpa 22 |
| IAM least privilege | +2 | Belum | Jadual principal→action→resource + IAM Policy Simulator |
| Liputan IaC penuh | +3 | Belum | Checkout bersih → plan akhir + recap |

## Format kod (+2)

```yaml
# .github/workflows/format.yml — pull_request
- run: terraform fmt -check -recursive terraform/
- run: terraform init -backend=false && terraform validate   # working-directory: terraform
```

Bukti: ![PR merah](../images/pr-format-red.png) ![Run hijau](../images/pr-format-green.png)

## Plan gate (+3)

- Identity AWS untuk PR dari repo sendiri; PR fork tanpa credential.
- Ruleset `main`: wajib PR + status check plan lulus.
- Bukti: ![Merge disekat](../images/pr-merge-blocked.png) ![Plan hijau](../images/pr-plan-green.png)

## Pages domain sendiri (+2)

- Cloudflare CNAME `docs` → `kengkorok.github.io` (DNS only semasa pengesahan), kemudian Enforce HTTPS.
- Bukti: URL `https://docs.GANTI-DOMAIN`.

## CI push ke ECR (+3)

- OIDC provider `token.actions.githubusercontent.com`, role publisher, trust `sub: repo:Kengkorok/devops-bootcamp-project:ref:refs/heads/main`.
- Trigger: push ke `main` yang mengubah `app/`. Permission: `contents: read`, `id-token: write`.
- Bukti: ![Workflow ECR](../images/workflow-ecr.png), digest log == digest ECR.

## CI deploy ke web (+4)

- `ssm:SendCommand` kepada controller (dokumen deployment sahaja), tunggu `Success`, smoke test domain.
- Ujian: ubah `shipName` → merge → perubahan nampak di web + tag baru dalam `docker inspect`.
- Rollback: jalankan playbook dengan SHA imej sebelumnya.

## Ansible tanpa 22 (+3)

Ulang `ping` dan `site.yml` melalui plugin SSM; simpan recap + ingress kedua SG tanpa 22.
Nota: sesi manusia melalui SSM **tidak** membuktikan Ansible guna SSM.

## IAM least privilege (+2)

- Role berasingan: web, monitoring, controller, CI.
- Bukti tanpa ubah resource: IAM Policy Simulator — web boleh pull imej sendiri, monitoring tiada izin push.

## Liputan IaC penuh (+3)

Kodkan bootstrap bucket, rangkaian, IAM, ECR, DNS/tunnel, aplikasi, stack pemantauan, data source, dashboard, tetapan repo/Pages.
Ulang dari checkout bersih, simpan plan akhir + recap. Rekod langkah manual yang masih ada (credential/domain).
