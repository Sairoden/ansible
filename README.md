# Palo Alto security policy — Ansible

Data-driven management of PAN-OS security policy rules on a standalone firewall.
Rules are defined as a YAML list in [`vars/security_rules.yml`](vars/security_rules.yml);
the play loops over them and commits once at the end.

## Layout

| File | Purpose |
|------|---------|
| `ansible.cfg` | Inventory path, prompts for the vault password |
| `requirements.yml` | The `paloaltonetworks.panos` collection |
| `inventory.yml` | The firewall host and its management IP |
| `group_vars/firewalls.yml` | The shared `panos_provider` connection dict |
| `group_vars/vault.yml` | Encrypted admin password |
| `vars/security_rules.yml` | The security policy, as data — **edit this to change rules** |
| `security_policy.yml` | The playbook: loop over rules, then commit |

## One-time setup

```bash
# 1. Install the collection and its Python SDK
ansible-galaxy collection install -r requirements.yml
pip install pan-os-python

# 2. Point the inventory at your firewall
#    edit inventory.yml -> ansible_host: <your firewall management IP>

# 3. Set the admin user (group_vars/firewalls.yml) and password (vault), then encrypt
#    edit group_vars/vault.yml -> panos_password: <real password>
ansible-vault encrypt group_vars/vault.yml
```

## Run

```bash
# Dry run — show what would change without committing
ansible-playbook security_policy.yml --check

# Apply for real (prompts for the vault password)
ansible-playbook security_policy.yml
```

## Editing the policy

Add, change, or remove entries in `vars/security_rules.yml`. The rules are
idempotent: re-running only pushes (and commits) what actually differs. Set a
rule's `state: absent` to delete it from the firewall.
# ansible
