# Bonus (max +22)

Status per 6 Disember 2026. Semua bukti di bawah diambil daripada run sebenar, bukan simulasi.

| Bonus | Mata | Status | Bukti |
|---|---|---|---|
| Format kod (`terraform fmt -check`) | +2 | **Siap** | PR #2: run `47659310877` gagal (exit 3, fmt), run `47660178362` lulus |
| Plan gate pada PR | +3 | **Siap** | PR #5 disekat ("Required checks failing"), PR #4 lulus 3/3 |
| Pages domain sendiri (`docs.korokk.com`) | +2 | **Siap** | `https://docs.korokk.com` + Enforce HTTPS |
| CI push ke ECR | +3 | **Siap** | Run `47656574896` → tag `8d28fb8f1915`, digest sama di ECR |
| CI deploy ke web (SSM Run Command) | +4 | **Siap** | Run `47668780311`: container web = tag commit `main` |
| Ansible tanpa 22 | +3 | **Siap** | `ok=49 changed=0 failed=0` melalui plugin SSM; tiada ingress 22 |
| IAM least privilege | +2 | **Siap** | Policy Simulator: 3 `allowed`, 5 `implicitDeny` ikut reka bentuk |
| Liputan IaC penuh | +3 | Belum | — |

Jumlah bonus yang sudah boleh dituntut: **+19**.

## Format kod (+2)

Workflow berjalan pada setiap PR ke `main`:

```yaml
# .github/workflows/format.yml
- run: terraform fmt -check -recursive -diff terraform/
- run: terraform init -backend=false -input=false && terraform validate
```

Bukti berpasangan — merah dahulu, kemudian hijau selepas betul:

| Run | Commit | Status | Sebab |
|---|---|---|---|
| `47659310877` | `582507f` | Failure | `terraform fmt -check` exit 3 — inden salah |
| `47659628287` | `127ab2b` | Failure | `terraform validate` — `Duplicate resource "null_resource"` |
| `47660178362` | `7aeecf8` | Success | fmt + validate lulus |

![PR merah](../images/pr-format-red.png)
![Run hijau](../images/pr-format-green.png)

Nota: kegagalan kedua bukan fmt, tetapi validate — menunjukkan kedua-dua langkah dalam workflow benar-benar jalan.

## Plan gate (+3)

Role `devops-ci-planner` mempercayai token OIDC dengan `sub: repo:Kengkorok/devops-bootcamp-project:pull_request`
— PR dari fork tidak menerima token untuk repo ini. Izin baca-sahaja: `s3:Get*`/`s3:List*` pada bucket state
dan bucket transfer, `ec2:Describe*`, `ecr:Describe*`/`List*`/`Get*`, `iam:Get*`/`List*`, `ssm:Describe*`/`List*`.

Workflow `plan.yml` jalan pada setiap PR: `terraform plan -lock=false` (role baca-sahaja tidak menulis `.tflock`
ke bucket state), hasil masuk Step Summary dan komen automatik pada PR.

Ruleset `main-protected` (Active): wajib pull request + status check `plan` lulus.

| PR | Kandungan | Keputusan |
|---|---|---|
| #4 | perubahan kecil | **success** — `No changes. Your infrastructure matches the configuration.` |
| #5 | sengaja rujuk `var.tiada_variable_ini` | **failure** — `Reference to undeclared input variable` |

PR #5 memaparkan **"Required checks failing"** dan butang merge dimatikan; PR #4 **"Ready to merge"** 3/3 hijau.

![Merge disekat](../images/pr-merge-blocked.png)
![Plan hijau](../images/pr-plan-green.png)

## Pages domain sendiri (+2)

- CNAME `docs` → `kengkorok.github.io`, awalnya DNS-only semasa pengesahan sijil.
- `_github-pages-challenge-kengkorok` TXT disahkan; CAA zon membenarkan `letsencrypt.org`.
- Selepas sijil terbit, **Enforce HTTPS** ditick.

URL: <https://docs.korokk.com>

## CI push ke ECR (+3)

Tiada access key disimpan di GitHub. GitHub membentangkan token OIDC, AWS mempercayainya melalui role `devops-ci-publisher`:

```hcl
condition {
  test     = "StringLike"
  variable = "token.actions.githubusercontent.com:sub"
  values = [
    "repo:Kengkorok/devops-bootcamp-project:ref:refs/heads/main",
    "repo:Kengkorok@*/devops-bootcamp-project@*:ref:refs/heads/main",  # bentuk dengan immutable ID
  ]
}
```

Izin role terhad pada satu repositori ECR: `BatchCheckLayerAvailability`, `InitiateLayerUpload`, `UploadLayerPart`, `CompleteLayerUpload`, `PutImage`, `GetDownloadUrlForLayer`, `GetAuthorizationToken`.

| Perkara | Nilai |
|---|---|
| Run | `47656574896` (Success, 26s) |
| Tag | `8d28fb8f1915` |
| Digest (log == ECR) | `sha256:7a7ec9141d7cd4d8b4f406f96c78f8ae74426e4eacd40165359c35f239f25989` |
| Masa tolak | 2026-12-06 21:59 (+08) |

![Workflow ECR](../images/workflow-ecr.png)

Nota debugging yang berguna untuk penilai: percubaan pertama gagal dengan
`Not authorized to perform sts:AssumeRoleWithWebIdentity` kerana GitHub kini memasukkan
immutable ID pemilik/repo dalam claim `sub`; pola `StringLike` di atas menampung kedua-dua bentuk.

## CI deploy ke web (+4)

`deploy.yml` dipicu oleh `workflow_run` selepas `Push imej ke ECR` berjaya — deploy hanya berlaku bila imej
benar-benar ada di ECR. Role `devops-ci-deployer` hanya boleh `ssm:SendCommand` ke **satu** instance
(controller) dengan dokumen `AWS-RunShellScript`; tiada SSH, tiada kuasa ubah infra.

Aliran: ECR push tag `<short-sha>` → SSM Run Command ke controller → `git reset --hard origin/main` →
`ansible-playbook site.yml -e ship_image=<ECR>/<short-sha>` → smoke test `https://web.korokk.com`.

| Perkara | Nilai |
|---|---|
| Run deploy | `47668780311` — **success** |
| Commit `main` | `6b3312bdc18a` |
| Imej dalam container web | `...final-project-kengkorok:6b3312bdc18a` |
| Smoke test | `https://web.korokk.com` → HTTP 200 |

![Deploy hijau](../images/workflow-deploy.png)
![Semakan imej dalam container](../images/deploy-verified.png)

Nota debugging: `aws ssm wait command-executed` hanya menunggu 100s manakala playbook ambil ~110s, jadi
workflow guna polling sendiri. `AWS-RunShellScript` pula jalankan `/bin/sh` (dash), bukan bash — `set -euo pipefail`
gagal dan ditukar kepada `set -eu`.

Rollback: `workflow_dispatch` pada commit imej sebelumnya, atau di controller
`ansible-playbook site.yml -e ship_image=...:<sha-lama>`.

## Ansible tanpa 22 (+3)

Ansible berhubung melalui plugin `amazon.aws.aws_ssm`, bukan SSH:

```ini
[all:vars]
ansible_connection=amazon.aws.aws_ssm
ansible_aws_ssm_region=ap-southeast-1
ansible_aws_ssm_bucket_name=devops-bootcamp-ssm-transfer-643254130249
```

| Server | Recap terakhir |
|---|---|
| `web01` | `ok=49 changed=0 failed=0` |
| `mon01` | `ok=18 changed=0 failed=0` |

`changed=0` bermakna playbook idempoten. Kedua-dua security group (`devops-public-sg`, `devops-private-sg`) tiada ingress port 22 — [security.tf](../../terraform/security.tf) hanya membuka 80 (0.0.0.0/0) dan 9100 (10.0.0.136/32).

![Recap Ansible](../images/ansible-recap-2.png)
![Security group](../images/security-groups.png)

Nota: sesi manusia masuk melalui SSM **bukan** bukti Ansible guna SSM — recap dengan `ansible_connection=aws_ssm` yang jadi bukti.

## IAM least privilege (+2)

Role dipisah ikut tugas, tiada satu role "admin untuk semua":

| Principal | Boleh | Tidak boleh |
|---|---|---|
| `devops-web-ssm-role` | SSM core, `ecr:GetAuthorizationToken`, pull imej repo projek | push imej, ubah infra |
| `devops-monitoring-ssm-role` | SSM core sahaja | apa-apa akses ECR |
| `devops-controller-ssm-role` | SSM core, `ecr:*` pada repo projek, `ssm:SendCommand` ke managed instance | ubah IAM, VPC |
| `devops-ci-publisher` | push ke satu repositori ECR (melalui OIDC) | apa-apa selain ECR |

Fail berkaitan: [`terraform/iam.tf`](../../terraform/iam.tf), [`terraform/ci.tf`](../../terraform/ci.tf).

### Bukti Policy Simulator

Dijalankan pada 2026-12-06 22:27 (+08) terhadap role sebenar — bukan andaian.

```
devops-web-ssm-role            ecr:PutImage               TIDAK BOLEH  (implicitDeny)
devops-web-ssm-role            ecr:BatchGetImage          BOLEH        (allowed)
devops-monitoring-ssm-role     ecr:GetAuthorizationToken  TIDAK BOLEH  (implicitDeny)
devops-monitoring-ssm-role     ecr:BatchGetImage          TIDAK BOLEH  (implicitDeny)
devops-controller-ssm-role     ecr:GetAuthorizationToken  BOLEH        (allowed)
devops-controller-ssm-role     ecr:PutImage               TIDAK BOLEH  (implicitDeny)
devops-ci-publisher            ecr:PutImage               BOLEH        (allowed)
devops-ci-publisher            iam:CreateUser             TIDAK BOLEH  (implicitDeny)
```

Log penuh: [`iam-simulator.txt`](iam-simulator.txt). Skrip boleh diulang: [`iam-simulator.sh`](iam-simulator.sh).

![IAM Policy Simulator](../images/iam-simulator.png)

Bacaan: web boleh tarik imej tetapi tidak boleh tolak; monitoring langsung tiada akses ECR;
controller boleh ambil token tetapi tidak boleh tolak; CI hanya boleh tolak ke satu repositori dan
tidak boleh mencipta pengguna IAM.
