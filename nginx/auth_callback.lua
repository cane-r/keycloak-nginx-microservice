-- -- auth_callback.lua - Lua script executed during the Nginx 'content' phase for the OIDC callback URI (/auth/callback).
-- -- This script is mapped to the 'location = /auth/callback' block in nginx.conf using 'content_by_lua_file'.
-- -- It handles the final step of the OIDC authorization code flow for the gateway client:
-- -- receiving the authorization code from Keycloak and exchanging it for tokens.

-- -- Require the lua-resty-openidc library.
-- -- This library provides the oidc object configured during worker initialization by openidc_init.lua.
-- local oidc = require("resty.openidc")

-- -- Options for the callback function.
-- -- This table must include the 'redirect_uri' that was used in the initial authorization request
-- -- and configured in both openidc_init.lua and Keycloak's "Valid Redirect URIs".
-- -- lua-resty-openidc uses this value for validation when making the backend POST request
-- -- to Keycloak's /token endpoint. It also uses it to retrieve the original requested URL
-- -- (stored in the 'state' parameter during the initial redirect).
-- local opts = {
--      redirect_uri = "http://localhost:8085/auth/callback"
-- }

-- -- Process the OIDC callback request.
-- -- This function automatically performs the necessary steps to complete the authorization code flow:
-- -- 1. Extracts the 'code' and 'state' parameters from the incoming request URI (e.g., from Keycloak's redirect).
-- -- 2. Makes a backend POST request directly from the Nginx worker to Keycloak's /token endpoint (using the configured client_id/secret from openidc_init.lua).
-- -- 3. Exchanges the authorization code for Access, ID, and Refresh tokens from Keycloak's /token endpoint response.
-- -- 4. Validates the 'state' parameter to mitigate CSRF attacks by comparing it to the temporary state stored locally (usually in a temporary cookie and/or shared dict) from the initial redirect.
-- -- 5. Validates the token signatures and essential claims (like issuer 'iss').
-- -- 6. Stores the specified session information (based on the 'session_contents' setting from openidc_init.lua) in Redis.
-- -- 7. Sets a secure HTTP-only session cookie on the user's browser that references the session data in Redis.
-- -- 8. Returns the URL that the user's browser should be redirected to next. This is typically the original URL the user requested before the OIDC login flow started (retrieved by comparing the 'state' parameter).
-- local res, err = oidc.callback(opts)

-- -- Check the result of the callback processing.
-- if res then
--     ngx.log(ngx.INFO, "OIDC callback successful. Redirecting browser to: ", res)
--     ngx.redirect(res)
-- else
--     ngx.log(ngx.ERR, "OIDC callback failed: ", err)
--     ngx.say("Authentication failed: ", err)
--     ngx.exit(ngx.HTTP_INTERNAL_SERVER_ERROR)
-- end

-- -- Note: The content_by_lua_file script's execution ends after calling ngx.redirect or ngx.exit.