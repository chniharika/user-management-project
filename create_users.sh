#!/bin/bash
# ---------------------------------------------------------
# Script Name: create_users.sh
# Purpose: Automate user account creation and management
# ---------------------------------------------------------

INPUT_FILE="users.txt"
PASSWORD_FILE="/var/secure/user_passwords.txt"
LOG_FILE="/var/log/user_management.log"

# Ensure secure directories exist
sudo mkdir -p /var/secure
sudo touch "$PASSWORD_FILE" "$LOG_FILE"
sudo chmod 600 "$PASSWORD_FILE" "$LOG_FILE"

echo "===== Starting user creation process =====" | sudo tee -a "$LOG_FILE"

# Read each line from the input file
while IFS=';' read -r username groups; do
    # Remove spaces
    username=$(echo "$username" | xargs)
    groups=$(echo "$groups" | xargs)

    # Skip blank or commented lines
    if [[ -z "$username" || "$username" == \#* ]]; then
        continue
    fi

    echo "Processing user: $username" | sudo tee -a "$LOG_FILE"

    # Create groups if they don’t exist
    IFS=',' read -ra group_list <<< "$groups"
    for grp in "${group_list[@]}"; do
        grp=$(echo "$grp" | xargs)
        if ! getent group "$grp" >/dev/null; then
            sudo groupadd "$grp"
            echo "Group '$grp' created." | sudo tee -a "$LOG_FILE"
        fi
    done

    # Check if user exists
    if id "$username" &>/dev/null; then
        echo "User '$username' already exists — skipping." | sudo tee -a "$LOG_FILE"
        continue
    fi

    # Create user with home directory
    sudo useradd -m -s /bin/bash -G "$groups" "$username"
    if [[ $? -ne 0 ]]; then
        echo "Error creating user '$username'." | sudo tee -a "$LOG_FILE"
        continue
    fi

    # Generate random 12-character password
    password=$(openssl rand -base64 9)
    echo "$username:$password" | sudo chpasswd

    # Save username and password to secure file
    echo "$username : $password" | sudo tee -a "$PASSWORD_FILE" >/dev/null

    echo "User '$username' created successfully." | sudo tee -a "$LOG_FILE"
done < "$INPUT_FILE"

echo "===== All operations completed =====" | sudo tee -a "$LOG_FILE"

