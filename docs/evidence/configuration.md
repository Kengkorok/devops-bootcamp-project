# Bukti — Konfigurasi (25%)

## Controller (5)

- [ ] `ansible --version`, `python3 --version` pada controller: ![Ansible](../images/ansible-version.png)
- [ ] `ansible all -i inventory.ini -m ping` → dua-dua `pong`, **tanpa** ingress 22: ![Ping SSM](../images/ansible-ping.png)
- [ ] AWS CLI v2 + `session-manager-plugin` dipasang: ![SSM plugin](../images/ssm-plugin.png)

## Docker melalui Ansible (5)

- [ ] `geerlingguy.docker` pada `hosts: all`.
- [ ] `docker version` pada ketiga-tiga host selepas play pertama.

## Aplikasi dalam container (5)

| Perkara | Nilai |
|---|---|
| Imej | `GANTI-ECR-URI:GANTI-SHA` |
| Digest | `sha256:GANTI` |
| Container | `ship`, `restart_policy: unless-stopped`, `published_ports: ["80:80"]` |

![Docker ps web](../images/docker-ps-web.png)
![Web hidup](../images/web-live.png)

## Imej di private ECR (5)

- [ ] Repo `devops-bootcamp/final-project-kengkorok`, private, tag = **SHA commit**.
- [ ] Digest dalam ECR sama dengan digest dalam log build.

![ECR image](../images/ecr-image.png)

## Playbook boleh diulang (5)

- [ ] Run pertama: recap `changed>=1`.
- [ ] Run kedua: recap **`failed=0 unreachable=0 changed=0`**.

![Recap kedua](../images/ansible-recap-2.png)

```bash
ansible-playbook -i inventory.ini site.yml   # jalankan dua kali, simpan recap kedua
```
