# Bukti — Pemantauan (20%)

## Prometheus (8)

- [ ] `playbook-exporter.yaml` guna `hosts: web`, role `prometheus.prometheus.node_exporter`.
- [ ] `prometheus.yaml` scrape target eksplisit:

```yaml
scrape_configs:
  - job_name: web
    static_configs:
      - targets: ["10.0.0.5:9100"]
```

- [ ] `/opt/monitoring/prometheus.yaml` di-mount `:ro`.
- [ ] Target UP:

![Target web UP](../images/target-up.png)

```bash
curl -fsS http://10.0.0.5:9100/metrics | grep node_cpu_seconds_total
curl -fsS http://127.0.0.1:9090/api/v1/targets | grep '"health":"up"'
```

## Dashboard Grafana (8)

- [ ] Data source Prometheus → `http://prometheus:9090`, Save & test hijau.
- [ ] Tiga panel: CPU %, RAM %, disk %, unit `percent`, tempoh 15 minit, refresh 15s.
- [ ] JSON dashboard dieksport ke `ansible/files/`.
- [ ] Akaun **Viewer** untuk penilai, pautan terus ke dashboard diuji dengan akaun itu.

![Dashboard tiga panel](../images/grafana-dashboard.png)
![Data source](../images/grafana-datasource.png)

PromQL:

```promql
100 * (1 - avg(rate(node_cpu_seconds_total{job="web",mode="idle"}[5m])))
100 * (1 - node_memory_MemAvailable_bytes{job="web"} / node_memory_MemTotal_bytes{job="web"})
100 * (1 - node_filesystem_avail_bytes{job="web",mountpoint="/"} / node_filesystem_size_bytes{job="web",mountpoint="/"})
```

## Metrik web server (4)

- [ ] `up{job="web"} = 1` dalam Explore.
- [ ] Graf bertambah selepas 15 minit (bukan garis rata).
- [ ] `curl http://10.0.0.5:9100/metrics` dari monitoring berjaya — bukti ingress `/32` betul, bukan `0.0.0.0/0`.

## Jika kosong

1. `curl -fsS http://127.0.0.1:3000/api/health` pada monitoring → Grafana hidup?
2. `docker compose -f /opt/monitoring/compose.yaml ps` + `logs grafana`.
3. Tunnel 502 tapi container sihat → semak origin `http://127.0.0.1:3000` dari lokasi connector.
4. Grafana hidup tapi tiada data → `/api/v1/targets`; semak label `job` dan tempoh dashboard.
