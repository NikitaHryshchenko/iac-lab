secret() {
  ansible-vault view --vault-password-file ~/.vault_pass ansible/group_vars/all/vault.yml |
    awk -v k="$1:" '$1 == k { gsub(/"/, "", $2); print $2 }'
}
export TF_VAR_db_password="$(secret vault_db_password)"
export TF_STATE_PASSWORD="$(secret vault_state_password)"
export PG_CONN_STR="postgres://terraform:${TF_STATE_PASSWORD}@127.0.0.1:5433/terraform_state?sslmode=disable"
# передати змінні у Windows-програму terraform.exe
export WSLENV="TF_VAR_db_password:PG_CONN_STR"
[ -n "$TF_VAR_db_password" ] && [ -n "$TF_STATE_PASSWORD" ]
