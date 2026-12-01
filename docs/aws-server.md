# AWS test server

How the hosted **test** backend is set up, how to check it, and how to rebuild it. Last checked: 2026-11-30.
No secrets in this file: the real values live only in `~/tranix/backend/.env` and `~/secrets/` on the server. Last update: 2026-12-01 (push + SMS on).

## 1. What exists (AWS account 6006-2731-5627, region Mumbai `ap-south-1`)

| Name | Instance | Public IP | Status |
| --- | --- | --- | --- |
| **backend-server** | `i-0fec66394fdd1650e`, t2.micro (1 GB), Amazon Linux 2023 | **13.204.64.25** | **In use.** Runs the backend + PostgreSQL |
| tranix-backend-new | `i-0e05ab0bc1d549e7c`, t2.micro, Amazon Linux 2023 | 13.201.190.208 | **Empty** (no Java, Docker or app). Stop it if not needed |
| RDS `tranix-rds-sg` | PostgreSQL | – | Not used by backend-server (it uses its own Docker Postgres). Only `launch-wizard-2` (tranix-backend-new) may connect |

- App / API: `http://13.204.64.25:8080/api/v1` — health `http://13.204.64.25:8080/actuator/health`
- Swagger (dev profile only): `http://13.204.64.25:8080/swagger-ui/index.html`
- Admin site: `http://13.204.64.25:8080/admin/index.html`
- **No Elastic IP:** a reboot keeps the IP, but *stop → start* gives a new one and the app breaks. Attach an Elastic IP before sharing builds widely.
- **HTTP only (no HTTPS).** Fine for testing; real users need a domain + TLS.

## 2. What runs on backend-server

| Part | How | Survives a reboot? |
| --- | --- | --- |
| Code | git clone in `~/tranix`; jar built with Maven: `~/tranix/backend/target/tranix-0.0.1-SNAPSHOT.jar` | yes (files) |
| Settings | `~/tranix/backend/.env` (read by the app because the working directory is `~/tranix/backend`) | yes |
| Database | Docker container `tranix-postgres` (postgres:16-alpine) on `127.0.0.1:5432`, restart policy `unless-stopped` | **yes** (since 2026-11-30) |
| Backend | systemd service `tranix-backend` (profile **dev**, Java 21, heap 256–512 MB), restarts on crash | **yes** (since 2026-11-30) |
| Memory | 2 GB swap file `/swapfile` (in `/etc/fstab`) | yes |
| Log | `~/tranix/backend/backend.log` (appended) | yes |
| Outside services | Push: Firebase (`PUSH_PROVIDER=fcm`, key `~/secrets/tranix-firebase.json`, mode 600) · SMS: Twilio trial (`SMS_PROVIDER=twilio`, `TWILIO_*` in `.env`, **every SMS redirected to 6381385481** with `SMS_REDIRECT_TO`) · Maps: OSRM + Nominatim (free, no key) · Payments: fake | yes |

**Profile = dev** (2026-11-30, for testing): OTP is always `123456`, seed users exist (9000000001 shipper, …03 driver, …05 receiver, **…06 admin**), Swagger is on, only 9000000006 is admin. ⚠️ Port 8080 is open to the whole internet, so **anyone who finds the IP can sign in as any number, including the admin**. Switch back to `prod` (or stop the server) after a test session.

## 3. Getting a terminal

The security groups allow SSH from AWS's browser connect (prefix list `pl-0fa83cebf909345ca`, `com.amazonaws.ap-south-1.ec2-instance-connect`) and from two fixed IPs.

EC2 → Instances → tick **backend-server** → **Connect** → **EC2 Instance Connect** → user `ec2-user` → **Connect**.

## 4. Everyday commands

| What | Command |
| --- | --- |
| Live log (Ctrl+C to stop) | `tail -f ~/tranix/backend/backend.log` |
| Only errors | `grep -E "ERROR\|WARN" ~/tranix/backend/backend.log \| tail -n 30` |
| Status | `systemctl status tranix-backend` · `sudo docker ps` |
| Restart backend | `sudo systemctl restart tranix-backend` |
| Stop backend | `sudo systemctl stop tranix-backend` |
| Memory | `free -m` |

Log times are UTC (add 5 h 30 min for IST).

## 4a. Push, SMS and maps

| Setting in `.env` | Value | Notes |
| --- | --- | --- |
| `PUSH_PROVIDER` | `fcm` | Needs `FCM_SERVICE_ACCOUNT_FILE` pointing to an existing key file, **otherwise the backend does not start** |
| `FCM_SERVICE_ACCOUNT_FILE` | `/home/ec2-user/secrets/tranix-firebase.json` | Firebase project tranix-7c812 (same as the app's `google-services.json`) |
| `SMS_PROVIDER` | `twilio` | `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `TWILIO_FROM` in `.env` |
| `SMS_REDIRECT_TO` | `6381385481` | Twilio **trial** can only reach verified numbers, so every SMS goes here. Remove it once Twilio is upgraded |
| `MAPS_PROVIDER` / `GEOCODING_PROVIDER` | `osrm` / `nominatim` | Free public services, rate-limited; fine for testing |
| `DEV_OTP` | (not set → `123456` in dev) | Testers sign in with 123456 because their own phones get no SMS on the trial |

Secrets are pasted by a person (never committed, never typed by a tool): open the file with `nano`, paste, `Ctrl+O`, `Enter`, `Ctrl+X`.
Check without showing values: `wc -c < ~/secrets/tranix-firebase.json; grep -E '^TWILIO_[A-Z_]+=.+' ~/tranix/backend/.env | cut -d= -f1`.
Switch back to fake push/SMS: `cp ~/env-before-push-sms.bak ~/tranix/backend/.env && sudo systemctl restart tranix-backend`.
Tested 2026-12-01: OTP SMS arrived on 6381385481; an admin wallet credit's push arrived on the phone signed in as 9000000001; Chennai → Vellore route 137.8 km.

## 5. Switch profile (dev ↔ prod)

```bash
# to prod (real OTPs by SMS, no Swagger unless SWAGGER_ENABLED=true, admins from ADMIN_MOBILES)
sudo sed -i 's/profiles.active=dev/profiles.active=prod/' /etc/systemd/system/tranix-backend.service
# to dev
sudo sed -i 's/profiles.active=prod/profiles.active=dev/' /etc/systemd/system/tranix-backend.service
# then
sudo systemctl daemon-reload && sudo systemctl restart tranix-backend
```

## 6. Deploy a new backend version

```bash
cd ~/tranix && git pull            # main
cd backend && ./mvnw -q -DskipTests package   # slow on 1 GB; swap is needed
sudo systemctl restart tranix-backend
tail -f backend.log                # wait for "Started TranixApplication", then check /actuator/health
```

## 7. Rebuild from scratch (what was done on 2026-11-30)

```bash
# database: start and keep it running after reboots
sudo docker update --restart unless-stopped tranix-postgres
sudo docker start tranix-postgres

# 2 GB swap
sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile && sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab

# backend as a service
sudo tee /etc/systemd/system/tranix-backend.service >/dev/null <<'EOF'
[Unit]
Description=Tranix backend
After=docker.service network-online.target
Wants=docker.service
[Service]
User=ec2-user
WorkingDirectory=/home/ec2-user/tranix/backend
ExecStart=/usr/bin/java -Xms256m -Xmx512m -Dspring.profiles.active=dev -jar target/tranix-0.0.1-SNAPSHOT.jar
Restart=always
RestartSec=15
StandardOutput=append:/home/ec2-user/tranix/backend/backend.log
StandardError=append:/home/ec2-user/tranix/backend/backend.log
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload && sudo systemctl enable --now tranix-backend
```

A brand-new server also needs: Docker (`sudo dnf install -y docker && sudo systemctl enable --now docker`), Java 21 (`sudo dnf install -y java-21-amazon-corretto-headless`), git, the repo clone, the Postgres container (see `backend/docker-compose.yml`) and the `.env` file (see `backend/.env.example`; set strong `JWT_SECRET` and `FILES_SIGNING_SECRET`).

## 8. What went wrong on 2026-11-27 (for the record)

The database container stopped (~14:45 UTC), the backend logged hundreds of "connection is not available" errors, then the server rebooted (15:05 UTC). Nothing came back because the backend had been started by hand (`nohup java …`) and the container had no restart policy. Fixed on 2026-11-30 with the service + restart policy above.

## 9. Undo

```bash
sudo systemctl disable --now tranix-backend && sudo rm /etc/systemd/system/tranix-backend.service && sudo systemctl daemon-reload
sudo docker update --restart no tranix-postgres
sudo swapoff /swapfile && sudo rm /swapfile   # and delete the /swapfile line in /etc/fstab
```
Security groups: remove the SSH rule with source `pl-0fa83cebf909345ca` ("AWS browser connect") from `launch-wizard-1` / `launch-wizard-2`.
