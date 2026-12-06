# Bukti — Domain dan akses (15%)

## Domain aplikasi (5)

| Perkara | Nilai |
|---|---|
| Hostname | `web.GANTI-DOMAIN` |
| Jenis | A record → EIP web `GANTI` |
| Proxy Cloudflare | **on** |
| SSL/TLS mode | Flexible (origin HTTP) — terhad kepada hostname latihan sahaja |

![DNS web](../images/dns-web.png)
![Ship live](../images/web-live.png)

Jika 521/522: semak EIP terikat → rule TCP 80 → `devops-public-route` → IGW → `docker ps` pada web.

## Cloudflare Tunnel (7)

| Perkara | Nilai |
|---|---|
| Tunnel | `GANTI-NAMA`, jenis cloudflared (Linux) |
| Published route | `monitoring.GANTI-DOMAIN` → `http://127.0.0.1:3000` |
| Connector | Healthy |
| Token | secret store / Ansible Vault, `no_log: true` — **tidak** dalam repo, README atau screenshot |

![Tunnel Healthy](../images/tunnel-healthy.png)
![Grafana via tunnel](../images/grafana-public.png)

Egress diperlukan: TCP/UDP 7844 + DNS/HTTPS keluar melalui NAT.

## Monitoring terlindung daripada akses terus (3)

- [ ] Monitoring **tiada public IPv4**.
- [ ] SG monitoring tiada ingress awam untuk 3000/9090.
- [ ] Prometheus dan Grafana bind ke loopback (`127.0.0.1`).

![Monitoring tiada public IP](../images/monitoring-no-public-ip.png)
![SG monitoring](../images/sg-monitoring.png)
