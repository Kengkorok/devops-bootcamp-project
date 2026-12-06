# Bukti — Konfigurasi (25%)

## Controller (5)

- [x] `ansible --version`, `python3 --version` pada controller: ![Ansible](../images/ansible-version.png)
- [x] `ansible all -i inventory.ini -m ping` → dua-dua `pong`, **tanpa** ingress 22: ![Ping SSM](../images/ansible-ping.png)
- [x] AWS CLI v2 + `session-manager-plugin` dipasang: ![SSM plugin](../images/ssm-plugin.png)

Controller tiada IP awam. Semua sesi masuk melalui `aws ssm start-session`, dan Ansible guna
`ansible_connection=amazon.aws.aws_ssm` — bukan SSH.

## Docker melalui Ansible (5)

- [x] `geerlingguy.docker` pada `hosts: all` — satu play, tiga host.
- [x] `docker version` pada web dan monitoring selepas play pertama.

## Aplikasi dalam container (5)

| Perkara | Nilai |
|---|---|
| Imej | `643254130249.dkr.ecr.ap-southeast-1.amazonaws.com/devops-bootcamp/final-project-kengkorok:6b3312bdc18a` |
| Digest | `sha256:fa4df5f510c903ab33c9ace47e297a29a29f2fd8dc219ad30e4ff939dea42949` |
| Container | `ship`, `restart_policy: unless-stopped`, `published_ports: ["80:80"]` |
| Saiz imej | ~29 MB (nginx + aset statik hasil build Vite) |

![Docker ps web](../images/docker-ps-web.png)
![Web hidup](../images/web-live.png)

Playbook deploy: `site.yml` → play `Deploy Ship dari private ECR` (login, jalankan container,
kemudian `uri` semak `http://127.0.0.1:80/` pulang 200).

## Imej di private ECR (5)

- [x] Repo `devops-bootcamp/final-project-kengkorok`, private, `scanOnPush=true`, tag = **12 aksara pertama SHA commit**.
- [x] Digest dalam ECR sama dengan digest dalam log workflow `Push imej ke ECR`.

![ECR image](../images/ecr-image.png)

## Playbook boleh diulang (5)

- [x] Run pertama: recap `changed>=1` (container dan servis dicipta).
- [x] Run kedua: recap **`failed=0 unreachable=0 changed=0`** pada `web01` dan `mon01`.

![Recap kedua](../images/ansible-recap-2.png)

```bash
ansible-playbook -i inventory.ini site.yml   # jalankan dua kali, simpan recap kedua
```

Dua task sengaja ditanda `changed_when: false` supaya `changed=0` jujur, bukan dicapai dengan
menyembunyikan kerja:

- `Token ECR` pada controller — token baharu setiap run, bukan perubahan konfigurasi.
- `Log masuk ke registry ECR pada web` — sama sebabnya.
