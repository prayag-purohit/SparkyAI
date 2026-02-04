# SparkyFitness Free Hosting Guide (GCP + DuckDNS)

**Goal**: Host SparkyFitness for **$0/month** on Google Cloud Platform with HTTPS security.

## ⚠️ Critical for Canadians (and non-US users)
The **"Always Free"** tier for the VM (`e2-micro`) is **ONLY** available in these specific US regions:
- **`us-east1` (South Carolina)** <--- Best for Eastern Canada (Toronto/Montreal)
- **`us-west1` (Oregon)** <--- Best for Western Canada (Vancouver)
- **`us-central1` (Iowa)**

> **Do NOT** choose `northamerica-northeast1` (Montreal) or `northamerica-northeast2` (Toronto). They are **NOT** free. You must host in the US to pay $0. The speed difference is unnoticeable.

---

## Phase 1: Create the Cloud Server

1. **Go to Google Cloud Console**: [console.cloud.google.com](https://console.cloud.google.com)
2. **Create a New Project**: Call it `sparky-fitness`.
3. **Navigate to Compute Engine** > **VM Instances**.
4. **Click "Create Instance"** and use EXACTLY these settings:
    - **Name**: `sparky-vm`
    - **Region**: `us-east1` (or `us-west1`) **<-- IMPORTANT**
    - **Zone**: Any (e.g., `us-east1-b`)
    - **Machine Configuration**:
        - Series: `E2`
        - Machine Type: `e2-micro` (2 vCPU, 1 GB memory)
    - **Boot Disk**:
        - Click "Change"
        - OS: `Ubuntu`
        - Version: `Ubuntu 22.04 LTS` (x86/64)
        - Boot disk type: `Standard persistent disk` **<-- IMPORTANT**
        - Size: `30` GB
    - **Firewall**:
        - Check `[x] Allow HTTP traffic`
        - Check `[x] Allow HTTPS traffic`
5. **Click Create**.

### Secure the IP
1. Go to **VPC Network** > **IP addresses**.
2. Find the IP attached to `sparky-vm`.
3. Click "Reserve" (or promote to static) to ensure it never changes. This is free.

---

## Phase 2: Get a Free Domain (DuckDNS)

1. Go to [duckdns.org](https://www.duckdns.org) and login (with Google/GitHub).
2. Create a domain (e.g., `sparky-fitness-myname`).
    - Full domain will be: `sparky-fitness-myname.duckdns.org`
3. Update the **current ip** to match your VM's External IP (from Phase 1).

---

## Phase 3: Server Setup

1. **SSH into your VM**: On the GCP Console, click the **SSH** button next to your instance.
2. **Clone YOUR Repo**:
   ```bash
   git clone https://github.com/prayag-purohit/SparkyAI.git
   cd SparkyAI
   ```
3. **Run the Setup Script** ( Installs Docker + Swap File):
   ```bash
   chmod +x setup_vm.sh
   ./setup_vm.sh
   ```
   *(Note: You might need to `exit` and SSH back in for Docker permissions to take effect)*

---

## Phase 4: Configuration

1. **Create your Secrets file**:
   ```bash
   cp .env.example .env
   nano .env
   ```
2. **Edit the following variables**:
   - `SITE_ADDRESS`: `sparky-fitness-myname.duckdns.org` (Your DuckDNS domain)
   - `SPARKY_FITNESS_FRONTEND_URL`: `https://sparky-fitness-myname.duckdns.org`
   - `GEMINI_API_KEY`: Paste your key.
   - `POSTGRES_PASSWORD`: Make up a secure password.
   - `SPARKY_FITNESS_DB_PASSWORD`: Match the one above.

3. **Save and Exit**: Press `Ctrl+O`, `Enter`, `Ctrl+X`.

---

## Phase 5: Launch!

1. **Start the App**:
   ```bash
   docker-compose up -d --build
   ```
2. **Wait ~2 minutes**: The first build takes time.
3. **Visit your site**: `https://sparky-fitness-myname.duckdns.org`
   - *It should load securely with the padlock icon!*

---

## Maintenance

- **Update App**:
  ```bash
  git pull
  docker-compose up -d --build
  ```
- **Backup**:
  Run `./backup.sh` (once you create it) to save your database.

---

## Database Management

### ✅ Automatic Initialization
The app **automatically creates the database structure** on the first launch. You do not need to run manual scripts.

### 🔄 Restoring Existing Data
If you have a backup file (like `db_schema_backup.sql`):
1.  **Transfer it to the VM** (Run on your local PC):
    ```bash
    gcloud compute scp db_schema_backup.sql sparky-vm:~/SparkyAI/ --zone=us-east1-c
    ```
2.  **Import it** (Run on VM):
    ```bash
    # Wait for the DB to start (about 30s after deploy)
    cat db_schema_backup.sql | docker-compose exec -T db psql -U sparky -d sparkyfitness_db
    ```
