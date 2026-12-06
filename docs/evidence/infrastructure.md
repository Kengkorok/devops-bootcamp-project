# Bukti — Infrastruktur (30%)

Nilai di bawah disemak terus daripada AWS CLI pada 7 Disember 2026.

## Backend S3 (5)

- [x] Bucket `bootcamp-2026-safwan-643254130249-ap-southeast-1-an`, region `ap-southeast-1`, Block Public Access **on** (keempat-empat tetapan `true`), versioning **Enabled**, enkripsi lalai AES256.
- [x] `terraform/provider.tf` guna backend `s3` + `use_lockfile = true`, key `final-project/terraform.tfstate` (berasingan daripada state latihan).
- [x] Bucket + tetapan (sebelum apply): ![Bucket S3](../images/s3-bucket.png)
- [x] Folder `final-project/` muncul selepas apply: ![State S3](../images/state-s3.png)

## Rangkaian VPC (10)

| Perkara | Nilai | Bukti |
|---|---|---|
| VPC | `devops-vpc` 10.0.0.0/24 | ![VPC](../images/vpc.png) |
| Public subnet | 10.0.0.0/25 | — |
| Private subnet | 10.0.0.128/25 | — |
| IGW + public route table | `devops-public-route` | ![Public route](../images/route-public.png) |
| NAT GW + private route table | `devops-ngw`, `devops-private-route` | ![Private route](../images/route-private.png) |
| Association | kedua-dua subnet terikat eksplisit | ![Association](../images/route-tables.png) |
| EIP | dua berasingan (web + NAT) | ![EIP](../images/eip.png) |

`terraform plan` pada 7 Disember: **No changes. Your infrastructure matches the configuration.**

## Security group (5)

| SG | Ingress | Nota |
|---|---|---|
| `devops-public-sg` | 80 dari 0.0.0.0/0, 9100 dari **10.0.0.136/32** | tiada 22 |
| `devops-private-sg` | tiada ingress langsung | Grafana/Prometheus dalaman sahaja |

![Security groups](../images/security-groups.png)

## Tiga EC2 (10)

| Nama | IP persendirian | Subnet | Public IP | Instance profile |
|---|---|---|---|---|
| web | 10.0.0.5 | public | EIP `52.77.88.137` | `devops-web-instance-profile` |
| controller | 10.0.0.135 | private | tiada | `devops-controller-instance-profile` |
| monitoring | 10.0.0.136 | private | tiada | `devops-monitoring-instance-profile` |

Semua `t3.small`, Ubuntu, root volume **encrypted**, IMDS `HttpTokens=required` (IMDSv2 sahaja),
dan role SSM core supaya muncul **Online** dalam Fleet Manager.

![Instances](../images/ec2-instances.png)
![SSM Fleet Online](../images/ssm-fleet.png)

Tiada key pair dan tiada ingress 22 — satu-satunya jalan masuk ialah SSM.

## IAM least privilege (bonus +2)

| Principal | Action | Resource |
|---|---|---|
| web | `ecr:GetAuthorizationToken` | `*` |
| web | `ecr:BatchGetImage`, `GetDownloadUrlForLayer`, `BatchCheckLayerAvailability` | ARN repo projek sahaja |
| monitoring | SSM core sahaja | — |
| controller | SSM core + `ssm:SendCommand` | tag `Project=devops-bootcamp-final` |
| CI publisher | push imej | repo projek sahaja, melalui OIDC |
| CI planner | `s3:Get*`, `ec2/ecr/iam/ssm:Describe|Get|List` | baca-sahaja |
| CI deployer | `ssm:SendCommand` | satu instance controller |

Bukti boleh diulang: [`iam-simulator.sh`](iam-simulator.sh) — 3 `allowed`, 5 `implicitDeny`.
