export TF_VAR_keycloak_password='YOUR_STRONG_PASSWORD'
export TF_VAR_postgres_admin_password='YOUR_ADMIN_PASSWORD'

tofu apply -target=module.apisix

export SOPS_AGE_KEY_FILE=/home/ubuntu/Downloads/sec/generated/age.key; sops --config /home/ubuntu/Downloads/sec/generated/.sops.yaml --decrypt --input-type yaml --output-type yaml /home/ubuntu/Downloads/sec/secrets/secrets.enc.yml
