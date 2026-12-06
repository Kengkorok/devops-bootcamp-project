# Bukti — Domain dan akses (15%)

## Domain aplikasi (5)

| Perkara | Nilai |
|---|---|
| Hostname | `web.korokk.com` |
| Jenis | A record → EIP web `52.77.88.137` |
| Proxy Cloudflare | **on** (awan oren) |
| SSL/TLS mode | Flexible — origin HTTP pada port 80 |
| Semakan | `curl -sSI https://web.korokk.com` → `HTTP/2 200` |

![DNS web](../images/dns-web.png)
![Ship live](../images/web-live.png)

Jika 521/522: semak EIP terikat → rule TCP 80 → `devops-public-route` → IGW → `docker ps` pada web.

## Cloudflare Tunnel (7)

| Perkara | Nilai |
|---|---|
| Connector | servis systemd `cloudflared` pada monitoring, `--token-file /etc/cloudflared/token` |
| Status | `ActiveState=active`, `SubState=running`; precheck HTTP/2 + Cloudflare API `pass` |
| Published route | `monitoring.korokk.com` → `http://127.0.0.1:3000` |
| Token | fail `/etc/cloudflared/token` pada host, `chmod 600` — **tidak** dalam repo, README atau screenshot |
| Semakan | `curl -sSI https://monitoring.korokk.com` → `302` ke `/login` |

![Tunnel Healthy](../images/tunnel-healthy.png)
![Grafana via tunnel](../images/grafana-public.png)

Egress diperlukan: TCP/UDP 7844 + DNS/HTTPS keluar melalui NAT.

## Monitoring terlindung daripada akses terus (3)

- [x] Monitoring **tiada public IPv4** — subnet private, tiada EIP.
- [x] `devops-private-sg` tiada ingress langsung; port 3000/9090 tidak pernah dibuka.
- [x] Prometheus dan Grafana bind loopback sahaja — `127.0.0.1:9090:9090` dan `127.0.0.1:3000:3000` dalam `ansible/compose.yaml`.

![Monitoring tiada public IP](../images/monitoring-no-public-ip.png)
![SG monitoring](../images/sg-private.png)
