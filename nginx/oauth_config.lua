local export = {}

export.oauth_opts = {
    discovery = "http://keycloak:8080/realms/realm/.well-known/openid-configuration",
    introspection_endpoint_auth_method = "client_secret_post",
    client_id = "NGINX",
    client_secret = "fGPiD6DYoi5NbOkXyKYktdkf2GqvmWEi",
    redirect_uri_scheme = "http",
    -- if user hits /caller , authenticate and redirect back to /caller
    redirect_uri = "http://localhost:8085/caller",
    use_session = true,
    bearer_only = false,
    scope = "openid email profile USER",
    access_token_expires_in = 10
}

return export 