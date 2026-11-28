# Rotate the database password of an environment

The password exists only in the Kubernetes Secret and in PostgreSQL. OpenTofu generates a new one when `secret_revision` is raised; PostgreSQL must be told about it, because it reads the password only when its data directory is created.

The revision applies to every environment, so steps 2–5 are needed in each environment where the application runs. The example shows staging.

1. Raise `secret_revision` in `infra/tofu/variables.tf` by one and run `make cluster`. The Secret holds the new password; the running pods still use the old one.
2. Restart the database, so that its container sees the new Secret, and wait for it:

   ```sh
   tools/dev/ops.sh kubectl -n open-notebook-staging rollout restart statefulset/open-notebook-database
   tools/dev/ops.sh kubectl -n open-notebook-staging rollout status statefulset/open-notebook-database
   ```

3. Set the new password in PostgreSQL. The value is expanded inside the pod and never appears on a terminal; it is alphanumeric, so it needs no quoting:

   ```sh
   tools/dev/ops.sh kubectl -n open-notebook-staging exec statefulset/open-notebook-database -- \
     sh -c 'psql -q -U open_notebook -d open_notebook -c "ALTER USER open_notebook PASSWORD '"'"'$POSTGRES_PASSWORD'"'"'"'
   ```

4. Restart the processes that connect: `tools/dev/ops.sh kubectl -n open-notebook-staging rollout restart deployment`.
5. Check: `make smoke-cluster ENV=staging` passes.

The environment cannot reach its database between steps 2 and 4.

Exercised on 2026-11-28 on staging: 67 seconds from step 1 to a passing smoke test ([evidence](../evidence/phase-07-kubernetes.md)).
