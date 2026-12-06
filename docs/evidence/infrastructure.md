# Bukti — Infrastruktur (30%)


## Backend S3 (5)

- [ ] Bucket: `bootcamp-2026-safwan-643254130249-ap-southeast-1-an`, region `ap-southeast-1`, Block Public Access **on**, versioning **on**, enkripsi lalai **on**.
- [ ] `terraform/provider.tf` guna backend `s3` + `use_lockfile = true`, key `final-project/terraform.tfstate`.
- [x] Bucket + tetapan (sebelum apply): ![Bucket S3](../images/s3-bucket.png)
- [ ] Folder `final-project/` muncul selepas apply: ![State S3](../images/state-s3.png)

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

## Security group (5)

| SG | Ingress | Nota |
|---|---|---|
| `devops-public-sg` | 80 dari 0.0.0.0/0, 9100 dari **10.0.0.136/32** | tiada 22 |
| `devops-private-sg` | tiada ingress awam | Grafana/Prometheus dalaman sahaja |

![Security groups](../images/security-groups.png)

## Tiga EC2 (10)

| Nama | IP persendirian | Subnet | Public IP | Profile |
|---|---|---|---|---|
| web | 10.0.0.5 | public | EIP `GANTI` | `GANTI-web-profile` |
| controller | 10.0.0.135 | private | tiada | `GANTI-controller-profile` |
| monitoring | 10.0.0.136 | private | tiada | `GANTI-monitoring-profile` |

![Instances](../images/ec2-instances.png)
![SSM Fleet Online](../images/ssm-fleet.png)

## IAM least privilege (bonus +2)

| Principal | Action | Resource |
|---|---|---|
| web | `ecr:GetAuthorizationToken` | `*` |
| web | `ecr:BatchGetImage`, `GetDownloadUrlForLayer`, `BatchCheckLayerAvailability` | ARN repo projek sahaja |
| monitoring | (SSM sahaja) | — |
| controller | `ssm:StartSession` + bucket pemindahan | 2 instance sasaran |
| CI publisher | `ecr:*` push | repo projek sahaja |
