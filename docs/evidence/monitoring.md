# Bukti — Pemantauan (20%)

## Prometheus (8)

- [x] `playbook-exporter.yaml` guna `hosts: web`, role `prometheus.prometheus.node_exporter`.
- [x] `prometheus.yaml` scrape target eksplisit:

```yaml
scrape_configs:
  - job_name: web
    static_configs:
      - targets: ["10.0.0.5:9100"]
```

- [x] `/opt/monitoring/prometheus.yaml` di-mount `:ro` (lihat `ansible/compose.yaml`).
- [x] Container: `prom/prometheus:v3.6.0`, port `127.0.0.1:9090`.
- [x] Target UP — `/api/v1/targets` pulang `"health":"up"` untuk dua job (prometheus sendiri + web).

![Target web UP](../images/target-up.png)

```bash
curl -fsS http://10.0.0.5:9100/metrics | grep node_cpu_seconds_total
curl -fsS http://127.0.0.1:9090/api/v1/targets | grep '"health":"up"'
```

## Dashboard Grafana (8)

- [x] Data source Prometheus → `http://prometheus:9090`, Save & test hijau.
- [x] Tiga panel: CPU %, RAM %, disk %, unit `percent`, tempoh 15 minit, refresh 15s.
- [x] JSON dashboard dieksport ke `ansible/files/grafana-dashboard.json` (597 baris).
- [x] Akaun `penilai` dicipta untuk penilai; pautan terus: `https://monitoring.korokk.com/d/web-server-metrics/web-server-cpu-ram-disk`.

![Dashboard tiga panel](../images/grafana-dashboard.png)
![Data source](../images/grafana-datasource.png)

Grafana `grafana/grafana:12.2.0`, `GF_SERVER_ROOT_URL=https://monitoring.korokk.com`.

PromQL:

```promql
100 * (1 - avg(rate(node_cpu_seconds_total{job="web",mode="idle"}[5m])))
100 * (1 - node_memory_MemAvailable_bytes{job="web"} / node_memory_MemTotal_bytes{job="web"})
100 * (1 - node_filesystem_avail_bytes{job="web",mountpoint="/"} / node_filesystem_size_bytes{job="web",mountpoint="/"})
```

## Metrik web server (4)

- [x] `up{job="web"} = 1` dalam Explore — disemak melalui API Grafana, `status 200`, frame `up` keluar data.
- [x] Graf bergerak selepas 15 minit (bukan garis rata).
- [x] `curl http://10.0.0.5:9100/metrics` dari monitoring berjaya (`200`) — bukti ingress `/32` betul, bukan `0.0.0.0/0`.

## Jika kosong

1. `curl -fsS http://127.0.0.1:3000/api/health` pada monitoring → Grafana hidup?
2. `docker compose -f /opt/monitoring/compose.yaml ps` + `logs grafana`.
3. Tunnel 502 tapi container sihat → semak origin `http://127.0.0.1:3000` dari lokasi connector.
4. Grafana hidup tapi tiada data → `/api/v1/targets`; semak label `job` dan tempoh dashboard.
