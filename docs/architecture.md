# Seni bina

## Infra
Untuk final project ni, menggunakan AWS region ap-southeast-1. Infrastruktur terdiri daripada tiga EC2 instance dalam satu VPC, iaitu web server, controller dan monitoring server.

Hanya web server boleh diakses secara public. Controller dan monitoring server berada dalam private subnet dan akses kedua-duanya melalui SSM.

| Komponen | Nilai |
|---|---|
| Region | `ap-southeast-1` |
| VPC | `devops-vpc` - `10.0.0.0/24` |
| Public subnet | `devops-public-subnet` - `10.0.0.0/25`, AZ `ap-southeast-1a` |
| Private subnet | `devops-private-subnet` - `10.0.0.128/25`, AZ `ap-southeast-1a` |
| Web | `10.0.0.5`, EIP `GANTI`, SG `devops-public-sg`, port 80 (0.0.0.0/0) + 9100 (10.0.0.136/32) |
| Controller | `10.0.0.135`, private, no public IP, SG `devops-private-sg`, akses SSM |
| Monitoring | `10.0.0.136`, private, no public IP, Grafana `127.0.0.1:3000` + tunnel |
| ECR | `devops-bootcamp/final-project-kengkorok` |

### Backend state (S3)

Bucket yang dipakai ialah bucket akaun sendiri - versioning, Block Public Access dan encryption AES256 sudah hidup sebelum projek bermula. Projek guna key berasingan (`final-project/`), jadi state latihan (`grafana/`, `terraform2/` …) tidak terusik.

![Bucket state S3 sebelum apply](images/s3-bucket.png)

S3 sebelum apply.

| Tetapan bucket | Nilai |
|---|---|
| Bucket | `bootcamp-2026-safwan-643254130249-ap-southeast-1-an` |
| Region | `ap-southeast-1` |
| Versioning | Enabled |
| Block Public Access | Keempat-empat setting ON |
| Default Encryption | AES256 (SSE-S3), bucket key enabled |
| Key projek | `final-project/terraform.tfstate` (+ `.tflock` semasa plan/apply) |

## Screeshot

![architecture VPC dan laluan](images/architecture.png)

## Network Traffic Flow

**web server:**
Domain web menggunakan Cloudflare Proxy dengan A record yang menghala ke Elastic IP web server.

Request daripada browser akan melalui Cloudflare dan Internet Gateway sebelum sampai ke Nginx yang berjalan dalam Docker container pada port 80.

**Private Subnet**

Controller dan monitoring server tak mempunyai public IP. Kedua-dua instance menggunakan NAT Gateway untuk mendapatkan akses internet bagi tujuan seperti:

Download dan update package, Akses AWS Systems Manager, Akses ECR, Sambungan Cloudflare Tunnel.

**Monitoring:**
Prometheus ambil metrics daripada node_exporter pada web server melalui port 9100.

Port ini hanya membenarkan sambungan daripada private IP monitoring server (10.0.0.136/32).

Grafana pula berjalan pada 127.0.0.1:3000 dan diakses melalui Cloudflare Tunnel tanpa perlu membuka port 3000 kepada internet.

## Gambar

![VPC devops-vpc](images/vpc.png)

![Route table dalam devops-vpc](images/route-tables.png)

![Route public ke IGW](images/route-public.png)

![Route private ke NAT](images/route-private.png)

![Dua Elastic IP](images/eip.png)

![Security group public](images/security-groups.png)

![Security group private, tiada ingress](images/sg-private.png)

![Tiga instance](images/ec2-instances.png)

![SSM Fleet Online](images/ssm-fleet.png)

![Terraform state dalam S3](images/state-s3.png)

## Design Decisions

Single Availability Zone (AZ). Untuk skop final project ni, Setup ni lebih ringkas dan membantu mengurangkan kos, tetapi ia tidak menyediakan high availability AZ. SSM Instead of SSH. Menggunakan SSM untuk akses EC2 instance tanpa perlu membuka inbound port 22. Ansible juga menggunakan connection plugin amazon.aws.aws_ssm.

Elastic IP: Ada dua Elastic IP yang digunakan. Satu untuk web server dan satu lagi untuk NAT Gateway.
Nama resource: guna label devops- supaya resource projek ni mudah dikenal pasti.
