# OpenTofu

The root configuration is used to initialize OpenTofu and download every
provider required by the modules. This is the entry point for preparing an
airgapped environment and for transferring the provider cache to disconnected
machines.

The root configuration is **not** meant to deploy every module in one apply.
Each module is applied independently with a targeted apply:

```bash
tofu init
tofu apply -target=module.keycloak_postgres
tofu apply -target=module.keycloak
```

## Layout

- `modules/iam/postgres` provisions the Keycloak PostgreSQL database, role,
  schema, and grants.
- `modules/iam/keycloak` provisions a Keycloak realm, administrative group,
  administrative role backed by the built-in `realm-admin` client role, and an
  administrative user with a non-temporary password.

## Environment

The PostgreSQL module needs the PostgreSQL superuser credentials and the
Keycloak database password:

```bash
export TF_VAR_postgres_admin_username='postgres'
export TF_VAR_postgres_admin_database='postgres'
export TF_VAR_postgres_admin_password='YOUR_ADMIN_PASSWORD'
export TF_VAR_keycloak_password='YOUR_KEYCLOAK_DATABASE_PASSWORD'
```

The Keycloak module authenticates with the bootstrap administrator from the
`master` realm and then creates the realm-level administrative user:

```bash
export TF_VAR_keycloak_url='http://127.0.0.1:8080'
export TF_VAR_keycloak_bootstrap_admin_username='admin'
export TF_VAR_keycloak_bootstrap_admin_password='YOUR_BOOTSTRAP_ADMIN_PASSWORD'
export TF_VAR_keycloak_admin_password='YOUR_REALM_ADMIN_PASSWORD'
```

The realm, group, role, and user names can be overridden with the remaining
`TF_VAR_keycloak_*` variables defined in `variables.tf`.
