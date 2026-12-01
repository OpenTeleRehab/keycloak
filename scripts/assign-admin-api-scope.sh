#!/bin/bash
# Keycloak 26.8.2+ rejects Admin REST API tokens without the admin API audience.
# Assign the built-in kc-admin-api scope as a default scope to hi_backend so the services keep access.
# Idempotent: skips realms where the scope is already assigned.
set -euo pipefail

KCADM=/opt/keycloak/bin/kcadm.sh
CLIENT_ID=${CLIENT_ID:-hi_backend}
REALMS=${REALMS:-"hi hi-therapist hi-library"}
SCOPE=kc-admin-api

# Keycloak may still be starting, so retry the login for up to ~3 minutes
for i in $(seq 1 36); do
  if $KCADM config credentials --server http://localhost:8080/auth --realm master \
      --user "$KC_BOOTSTRAP_ADMIN_USERNAME" --password "$KC_BOOTSTRAP_ADMIN_PASSWORD" >/dev/null 2>&1; then
    break
  fi
  [ "$i" -eq 36 ] && { echo "Unable to log in to Keycloak as $KC_BOOTSTRAP_ADMIN_USERNAME"; exit 1; }
  sleep 5
done

for realm in $REALMS; do
  cid=$($KCADM get clients -r "$realm" -q clientId="$CLIENT_ID" --fields id --format csv --noquotes)
  sid=$($KCADM get client-scopes -r "$realm" --fields id,name --format csv --noquotes | grep ",$SCOPE$" | cut -d, -f1 || true)

  if [ -z "$cid" ] || [ -z "$sid" ]; then
    echo "$realm: client '$CLIENT_ID' or scope '$SCOPE' not found, skipped"
    continue
  fi

  if $KCADM get "clients/$cid/default-client-scopes" -r "$realm" --fields name --format csv --noquotes | grep -qx "$SCOPE"; then
    echo "$realm: $SCOPE already assigned to $CLIENT_ID"
  else
    $KCADM update "clients/$cid/default-client-scopes/$sid" -r "$realm"
    echo "$realm: $SCOPE assigned to $CLIENT_ID"
  fi
done
