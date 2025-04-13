#!/usr/bin/env bash

KEYCLOAK_HOST=${1:-"localhost:8080"}
REALM_NAME="realm";
CLIENT_1_NAME="CALLEE";
CLIENT_2_NAME="CALLER";

KEYCLOAK_ADMIN_TOKEN=$(curl -sX POST "http://$KEYCLOAK_HOST/realms/master/protocol/openid-connect/token" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=admin" \
  -d 'password=admin' \
  -d 'grant_type=password' \
  -d 'client_id=admin-cli' | jq -r '.access_token')

# echo $KEYCLOAK_ADMIN_TOKEN > ./admin-token.txt


# curl -sX POST "http://$KEYCLOAK_HOST/admin/realms" \
#   -H "Content-Type: application/json" \
#   -H "Authorization: Bearer $KEYCLOAK_ADMIN_TOKEN" \
#   -d '{"realm": "'$REALM_NAME'", "enabled": true}';

# echo "Created realm \"$REALM_NAME\"

# For deleting , HTTP DELETE TO http://$KEYCLOAK_HOST/admin/realms/{realm-name} with bearer token

# POST /admin/realms/{realm}/clients/{client-uuid}/roles


# curl -sX POST "http://$KEYCLOAK_HOST_PORT/admin/realms/$REALM_NAME/clients" \
#   -H "Authorization: Bearer $KEYCLOAK_ADMIN_TOKEN" \
#   -H "Content-Type: application/json" \
#   -d '{"clientId": "'$CLIENT_1_NAME'", "directAccessGrantsEnabled": true, "redirectUris": ["http://localhost:9080/*"]}';

# curl -sX POST "http://$KEYCLOAK_HOST_PORT/admin/realms/$REALM_NAME/clients" \
#   -H "Authorization: Bearer $KEYCLOAK_ADMIN_TOKEN" \
#   -H "Content-Type: application/json" \
#   -d '{"clientId": "'$CLIENT_2_NAME'", "directAccessGrantsEnabled": true, "redirectUris": ["http://localhost:9080/*"]}';


curl -sX POST "http://localhost:8080/admin/realms/realm/users" \
      -H "Authorization: Bearer $KEYCLOAK_ADMIN_TOKEN" \
      -H "Content-Type: application/json" \
      -d '{
            "username": "caner.siris",
            "enabled": true,
            "credentials": [{
              "type": "password",
              "value": "caner123"
            }]
          }';

echo "sample user created ..";