# Palo Alto Firewall — Automated Security Rules (Ansible)

This project pushes a list of **security policy rules** to a Palo Alto (PAN-OS)
firewall automatically. Instead of clicking through the firewall web UI to add
rules one by one, you write the rules once in a simple text file, run one
command, and Ansible creates/updates them all and commits the change.

**You do not need to be a programmer to run this.** Follow the steps below in order.

---

## Already on Linux or Mac? (Quick start)

If you'll run this from a machine that already has Ansible (a Linux/Mac control
node), **skip Steps 1–3** below — those are only for installing Linux on Windows.
Do this instead, from inside the project folder:

```bash
# 1. Install the Palo Alto collection + SDK (once)
ansible-galaxy collection install -r requirements.yml
pip install pan-os-python

# 2. Set the firewall IP, username, and password
nano inventory.yml                 # set ansible_host: <firewall management IP>
nano group_vars/firewalls.yml      # set panos_username if not "admin"
nano group_vars/vault.yml          # set the real firewall password
ansible-vault encrypt group_vars/vault.yml   # encrypt it (make up a vault passphrase)

# 3. Test (no changes), then apply
ansible-playbook security_policy.yml --check   # dry run
ansible-playbook security_policy.yml           # apply + commit
```

That's the whole flow. Steps 4–7 below explain these same commands in more
detail, and the [How to add/change/delete rules](#how-to-add-change-or-delete-rules),
[Troubleshooting](#troubleshooting), and [Glossary](#glossary) sections apply to
everyone regardless of OS.

---

## Table of contents

1. [What you need before starting](#1-what-you-need-before-starting)
2. [Step 1 — Install WSL (Linux on Windows)](#step-1--install-wsl-linux-on-windows)
3. [Step 2 — Open the project in WSL](#step-2--open-the-project-in-wsl)
4. [Step 3 — Install the tools (one command)](#step-3--install-the-tools-one-command)
5. [Step 4 — Tell it about your firewall](#step-4--tell-it-about-your-firewall)
6. [Step 5 — Set and encrypt the password](#step-5--set-and-encrypt-the-password)
7. [Step 6 — Test without changing anything](#step-6--test-without-changing-anything)
8. [Step 7 — Run it for real](#step-7--run-it-for-real)
9. [How to add, change, or delete rules](#how-to-add-change-or-delete-rules)
10. [Troubleshooting](#troubleshooting)
11. [What each file is](#what-each-file-is)
12. [Glossary](#glossary)

---

## 1. What you need before starting

- A **Windows 10/11 computer** with admin rights (to install WSL once).
- **Network access** from that computer to the firewall's **management IP**
  (the same IP you use to open the firewall's web login page).
- The firewall's **admin username and password** (an account allowed to make
  config changes via the API).
- About **15 minutes** for the one-time setup.

> ⚠️ This makes **real changes** to a real firewall. Do Step 6 (the safe test)
> first, and ideally try it against a lab/test firewall before production.

---

## Step 1 — Install WSL (Linux on Windows)

Ansible (the automation tool) runs on Linux, not Windows directly. WSL gives
Windows a built-in Linux environment. You only do this once.

1. Click the Windows **Start** button, type **PowerShell**, right-click
   **Windows PowerShell**, and choose **Run as administrator**.
2. In the blue window, type this and press **Enter**:

   ```powershell
   wsl --install
   ```

3. **Restart the computer** if it asks you to.
4. After restart, a black **Ubuntu** window opens and asks you to create a
   username and password. Pick anything and **write it down** — this is your
   Linux password, separate from the firewall password.

If the Ubuntu window doesn't open on its own, click **Start**, type **Ubuntu**,
and open it.

---

## Step 2 — Open the project in WSL

These project files live on your Windows drive. From the **Ubuntu** window, go
into the project folder by typing this and pressing **Enter**:

```bash
cd /mnt/c/pioneerDevAI/ansible
```

> Your Windows `C:\` drive appears inside Linux as `/mnt/c`, so
> `C:\pioneerDevAI\ansible` becomes `/mnt/c/pioneerDevAI/ansible`.

To confirm you're in the right place, type `ls` and press Enter — you should see
files like `security_policy.yml` and `README.md`.

---

## Step 3 — Install the tools (one command)

In the Ubuntu window, run:

```bash
bash bootstrap-wsl.sh
```

This installs Ansible and the Palo Alto plugin. It may ask for your **Linux
password** (the one from Step 1) and will take a few minutes. When it finishes
it prints a "Done" message.

Then turn the tools on for this window:

```bash
source .venv/bin/activate
```

> You must run `source .venv/bin/activate` **every time you open a new Ubuntu
> window** before running the firewall commands. If you forget, you'll see
> "command not found" errors.

---

## Step 4 — Tell it about your firewall

Open the inventory file in a simple text editor (nano) inside Ubuntu:

```bash
nano inventory.yml
```

Find this line and replace `192.0.2.1` with **your firewall's management IP**:

```yaml
          ansible_host: 192.0.2.1
```

Save and exit nano: press **Ctrl + O**, then **Enter**, then **Ctrl + X**.

Next, set the admin **username** (default is `admin`):

```bash
nano group_vars/firewalls.yml
```

Change `panos_username: admin` if your firewall login is different, then save
and exit the same way (Ctrl+O, Enter, Ctrl+X).

---

## Step 5 — Set and encrypt the password

The firewall password is kept in an encrypted file so it's never stored in
plain text.

1. Put the real password in the file:

   ```bash
   nano group_vars/vault.yml
   ```

   Change `change-me` to the firewall's real admin password, then save and exit
   (Ctrl+O, Enter, Ctrl+X).

2. Encrypt that file:

   ```bash
   ansible-vault encrypt group_vars/vault.yml
   ```

   It asks you to make up a **"New Vault password"** — this is a passphrase that
   protects the file. **Write it down.** You'll type it each time you run the
   playbook.

> From now on the password file is scrambled. To change the firewall password
> later, run `ansible-vault edit group_vars/vault.yml`.

---

## Step 6 — Test without changing anything

This is the safe dry run. It connects to the firewall and reports what it
*would* do, but makes **no changes**:

```bash
ansible-playbook security_policy.yml --check
```

Type your **Vault password** (from Step 5) when prompted.

- If you see a summary at the bottom with `changed=` numbers and no red
  `failed`, you're good to continue.
- If you see errors, check the [Troubleshooting](#troubleshooting) section.

---

## Step 7 — Run it for real

When the dry run looks right, apply the rules and commit them to the firewall:

```bash
ansible-playbook security_policy.yml
```

Type your **Vault password** when prompted. When it finishes with no `failed`
items, the rules are live on the firewall.

You can run this as many times as you like. It only changes what's different, so
re-running when nothing changed does nothing.

---

## How to add, change, or delete rules

All the rules live in one file: **`vars/security_rules.yml`**. Open it with:

```bash
nano vars/security_rules.yml
```

Each rule is a block that looks like this:

```yaml
  - name: Allow-Web-Outbound
    description: Permit standard web browsing from trust to untrust
    source_zone: ["trust"]
    destination_zone: ["untrust"]
    source_ip: ["any"]
    destination_ip: ["any"]
    application: ["web-browsing", "ssl"]
    service: ["application-default"]
    action: "allow"
    log_end: true
```

- **Add a rule:** copy an existing block, paste it, and change the values. Keep
  the spacing identical (it matters in these files — use spaces, never tabs).
- **Change a rule:** edit the values in place.
- **Delete a rule from the firewall:** add the line `state: "absent"` to that
  rule's block, then run the playbook. After it's removed you can delete the
  block from the file.

What the fields mean:

| Field | Meaning |
|-------|---------|
| `name` | A unique name for the rule |
| `source_zone` / `destination_zone` | Firewall zones (e.g. `trust`, `untrust`) |
| `source_ip` / `destination_ip` | Addresses, or `["any"]` |
| `application` | App-ID names (e.g. `web-browsing`, `ssl`, `dns`) or `["any"]` |
| `service` | Usually `["application-default"]` |
| `action` | `allow`, `deny`, or `drop` |
| `log_end` | `true` to log the session at the end |

Rules are applied in the order they appear in the file. After editing, run Step
6 (test) and then Step 7 (apply).

---

## Troubleshooting

| What you see | What it means / fix |
|--------------|---------------------|
| `command not found: ansible-playbook` | You forgot `source .venv/bin/activate` in this window. Run it, then retry. |
| `Timeout` / `Connection refused` / cannot connect | The computer can't reach the firewall IP. Check the IP in `inventory.yml`, network/VPN, and that the firewall management API is reachable. |
| `URLError` / certificate / SSL error | The firewall uses a self-signed cert. This is usually fine; if it blocks you, ask whoever set up the firewall about API access. |
| `Invalid credentials` / `403` | Wrong username or password. Fix the username in `group_vars/firewalls.yml`, or the password via `ansible-vault edit group_vars/vault.yml`. |
| `Decryption failed` / asks for vault password repeatedly | You typed the wrong **Vault** passphrase (the one from Step 5, not the firewall password). |
| `mapping values are not allowed` / YAML error | A spacing/indentation mistake in `vars/security_rules.yml`. Use spaces, keep blocks aligned like the examples. |

Want to check the rule file is formatted correctly **without** touching the
firewall? Run:

```bash
make validate
```

---

## What each file is

| File | Purpose | Do you edit it? |
|------|---------|-----------------|
| `vars/security_rules.yml` | **The list of firewall rules** | ✅ Yes — this is the main one |
| `inventory.yml` | The firewall's IP address | ✅ Yes — once |
| `group_vars/firewalls.yml` | The admin username + connection settings | ✅ Username only |
| `group_vars/vault.yml` | The encrypted firewall password | ✅ Via `ansible-vault` |
| `security_policy.yml` | The automation steps (the "playbook") | ❌ No |
| `requirements.yml` | List of plugins to install | ❌ No |
| `ansible.cfg` | Settings (asks for vault password) | ❌ No |
| `bootstrap-wsl.sh` | One-time installer for WSL | ❌ No (just run it) |
| `validate.ps1` / `Makefile` | Offline checks | ❌ No (just run them) |

---

## Glossary

- **WSL** — "Windows Subsystem for Linux." Lets Windows run Linux, which Ansible
  needs.
- **Ansible** — the automation tool that talks to the firewall for you.
- **Playbook** — the file (`security_policy.yml`) that lists the steps Ansible
  performs.
- **PAN-OS** — the operating system on Palo Alto firewalls.
- **Vault** — Ansible's way of encrypting secrets like passwords.
- **Commit** — on a Palo Alto firewall, changes aren't live until you "commit"
  them. The playbook does this for you automatically at the end.
- **Idempotent** — a fancy word meaning "safe to run repeatedly." Running it
  again only changes what's actually different.
