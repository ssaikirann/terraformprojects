#Steps performed for the terraform Manifest

1. Create a Storage account
2. Create a Key Vault
3. Virtual Network
4. Subnet
5. CIDR Ranges for the multiple subnets
6. NIC
7. Public IP Configuration
8. SSH Config
9. NSG Config and Association
10. Bastion Subnet
11. Bastion Host Configuration


VM extention from the VM-AADSSHLogin - Needs System Assigned Managed Identity,IAM Access-Then connects Bastion Host with AAD
 "properties": {
                "publisher": "Microsoft.Azure.ActiveDirectory",
                "type": "AADSSHLoginForLinux",
                "typeHandlerVersion": "1.0",
                "autoUpgradeMinorVersion": true
            }