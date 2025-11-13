# User Management Automation Script

## Overview
`create_users.sh` automates Linux user account setup. It reads `users.txt` with usernames and group memberships, then:

- Creates users with home directories.  
- Adds users to specified groups.  
- Generates 12-character random passwords.  
- Logs actions and handles existing users/groups safely.

---

## Repository Files
- `create_users.sh` – Automation script  
- `users.txt` – Input file  
- `.gitignore` – Excludes sensitive/generated files  
- `README.md` – This documentation  

---

## Input File Example (`users.txt`)
niha; sudo,dev,www-data
usha; sudo
sanju; dev,www-data
krish; sudo,dev
- Lines starting with `#` are ignored.  
- Whitespace is trimmed.  

---

## Script Workflow
1. Reads each line, skips comments.  
2. Parses username and groups.  
3. Checks if user exists; skips if yes.  
4. Creates missing groups and users.  
5. Creates home directories with correct ownership.  
6. Generates passwords and sets them.  
7. Logs actions to `/var/log/user_management.log`.  
8. Saves passwords to `/var/secure/user_passwords.txt`.  

---

## Usage
```bash
chmod +x create_users.sh
sudo ./create_users.sh users.txt
##Verification

Check users: id niha

Home directories: ls -l /home/

Logs: sudo cat /var/log/user_management.log

Passwords: sudo cat /var/secure/user_passwords.txt

Do not upload logs or password files to GitHub.
##security
Logs and passwords have 600 permissions.

Script handles existing users/groups safely.

Sensitive files excluded via .gitignore.
