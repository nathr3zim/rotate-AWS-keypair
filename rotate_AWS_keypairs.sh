#!/bin/bash

# Variables
REGION='eu-west-1'
NEW_KEYPAIR='./new-keypair.json'

# Function to handle AWS authentication via Environment Variables
setup_aws_auth() {
    echo "--- AWS Authentication ---"
    read -p "Enter current access-key: " AWS_ACCESS_KEY_ID
    
    # -s flag hides the user's input for the secret key
    read -s -p "Enter current secret-key: " AWS_SECRET_ACCESS_KEY
    echo ""
    
    # Exporting these variables tells the AWS CLI to use them temporarily 
    # for this script session, without writing them to your hard drive.
    export AWS_ACCESS_KEY_ID
    export AWS_SECRET_ACCESS_KEY
    export AWS_DEFAULT_REGION="$REGION"
}
while true; do
    echo ""
    echo "Select an operation:"
    echo "  1) Create new key pair"
    echo "  2) Deactivate key pair"
    echo "  3) Delete key pair"
    echo "  4) Exit"

	read -p "Option: " n
    case $n in
		1) 
			setup_aws_auth
			echo "Creating new key pair..."
			if aws iam create-access-key | tee "$NEW_KEYPAIR"; then
				echo "Keys rotated and saved in $NEW_KEYPAIR"
			else
				echo "Error: Failed to create new key pair."
			fi
			;;
		
		2) 
			setup_aws_auth
			read -p "Enter access-key to deactivate: " ACCESSKEY_TODEACTIV
			echo "Setting access key $ACCESSKEY_TODEACTIV to Inactive status..."
			if aws iam update-access-key --access-key-id "$ACCESSKEY_TODEACTIV" --status Inactive; then
				echo "Key deactivated successfully."
			else
				echo "Error: Failed to deactivate key."
			fi
			;;
		3) 
			setup_aws_auth
			read -p "Enter access-key to delete: " ACCESSKEY_TODELETE
			echo "Deleting key pair $ACCESSKEY_TODELETE..."
			if aws iam delete-access-key --access-key-id "$ACCESSKEY_TODELETE"; then
				echo "Key deleted successfully."
			else
				echo "Error: Failed to delete key."
			fi
			;;
		4) 
			echo "Exiting."
			exit 0
			;;
		*) 
			echo "Invalid option. Please try again."
			;;
	esac
done	