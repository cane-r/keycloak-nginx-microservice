local jwt = require("resty.jwt");
local oidc = require("resty.openidc");
local cjson = require("cjson");

local oauth_opts = {
    discovery = "http://keycloak:8080/realms/realm/.well-known/openid-configuration",
    introspection_endpoint_auth_method = "client_secret_post",
    client_id = "NGINX",
    client_secret = "fGPiD6DYoi5NbOkXyKYktdkf2GqvmWEi",
    redirect_uri_scheme = "http",
    redirect_uri = "http://localhost:8085/auth/callback",
    use_session = true,
    bearer_only = false,
    scope = "openid email profile USER",
    access_token_expires_in = 10
}
ngx.log(ngx.DEBUG, "Starting OIDC authentication")
-- oidc.bearer_jwt_verify(oauth_opts,token)
local res, err = oidc.authenticate(oauth_opts)
if err then
    ngx.log(ngx.ERR, "OIDC error: " .. err)
    ngx.status = 401
    ngx.say("Unauthorized: ", err)
    ngx.exit(ngx.HTTP_UNAUTHORIZED)
end
ngx.log(ngx.DEBUG, "OIDC success, token: " .. (res.access_token or "none"))
-- if res and res.access_token then
--     -- ngx.req.set_header("Authorization", "Bearer " .. res.access_token)
--     local jwt_key = ngx.shared.jwt_secrets:get("encryption_key")
--     --local encrypted_access = jwt.sign_jwe({alg="dir", enc="A256GCM"}, res.access_token, enc_key)
--     --local encrypted_refresh = jwt.sign_jwe({alg="dir", enc="A256GCM"}, res.refresh_token or "", enc_key)
--     --ngx.header["X-Access-Token"] = encrypted_access
--     --ngx.header["X-Refresh-Token"] = encrypted_refresh
--     ngx.header["X-Access-Token"] = res.access_token
--     ngx.header["X-Refresh-Token"] = res.refresh_token or ""
--     ngx.say(cjson.encode({
--         status = "authenticated",
--         access_token = res.access_token,
--         refresh_token = res.refresh_token,
--         token_type = "Bearer",
--         expires_in = auth_res.expires_in
--     }));
-- end
ngx.log(ngx.DEBUG, "OIDC success, token: " .. (res.access_token or "none"))
if res and res.access_token then
    ngx.req.set_header("Authorization", "Bearer " .. res.access_token)
    ngx.say(cjson.encode({
                status = "authenticated",
                access_token = res.access_token,
                refresh_token = res.refresh_token,
                token_type = "Bearer",
                expires_in = res.expires_in
            }));
end
