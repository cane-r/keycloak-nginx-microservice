

-- local jwt = require("resty.jwt")
-- local enc_key = ngx.shared.jwt_secrets:get("encryption_key")
-- local encrypted_token = ngx.var.http_x_access_token
-- if not encrypted_token then
--     ngx.redirect("/auth")
-- end
-- local decrypted_token, err = jwt:decrypt_payload(encrypted_token, enc_key)
-- if not decrypted_token then
--     ngx.log(ngx.ERR, "Decryption error: " .. (err or "unknown"))
--     ngx.status = 401
--     ngx.exit(ngx.HTTP_UNAUTHORIZED)
-- end
-- ngx.req.set_header("Authorization", "Bearer " .. decrypted_token)

local oidc = require("resty.openidc");
local oauth_config = require("oauth_config");
local helpers = require("helpers");
local path_config = require("path_config");
local request_uri = ngx.var.uri;
local uri = ngx.var.uri;

for _, path in ipairs(path_config.paths) do
    if request_uri == path or (helpers.startsWith(request_uri,path)
    or uri == "/"
   ) then
       ngx.log(ngx.DEBUG, "Request URI " .. request_uri .. " is in the pre-configured uri list , so not initiating auth mechanism : " .. (path or "none"))
       return;
     end
end

local oauth_opts = oauth_config.oauth_opts;
ngx.log(ngx.DEBUG, "Starting OIDC authentication")
local res, err = oidc.authenticate(oauth_opts)
if err then
    ngx.log(ngx.ERR, "OIDC error: " .. err)
    ngx.status = 401
    ngx.say("Unauthorized: ", err)
    ngx.exit(ngx.HTTP_UNAUTHORIZED)
end
ngx.log(ngx.DEBUG, "OIDC success, token: " .. (res.access_token or "none"))
if res and res.access_token then
    ngx.req.set_header("Authorization", "Bearer " .. res.access_token)
end


-- local jwt = require "resty.jwt"

-- -- Function to load the PEM file
-- local function load_public_key()
--     local file = io.open("/etc/nginx/keycloak-public.pem", "r")
--     if not file then
--         ngx.log(ngx.ERR, "Failed to open PEM file")
--         ngx.exit(ngx.HTTP_INTERNAL_SERVER_ERROR)
--     end
--     local key = file:read("*all")
--     file:close()
--     return key
-- end

-- local function validate_jwt()
--     local auth_header = ngx.var.http_Authorization
--     if not auth_header then
--         ngx.log(ngx.ERR, "Missing Authorization header")
--         ngx.exit(ngx.HTTP_UNAUTHORIZED)
--     end

--     local _, _, token = string.find(auth_header, "Bearer%s+(.+)")
--     if not token then
--         ngx.log(ngx.ERR, "Invalid token format")
--         ngx.exit(ngx.HTTP_UNAUTHORIZED)
--     end

--     -- Load the Keycloak public key from the PEM file
--     local public_key = load_public_key()

--     -- Verify the JWT using the loaded public key
--     local jwt_obj = jwt:verify(public_key, token)

--     if not jwt_obj.verified then
--         ngx.log(ngx.ERR, "JWT verification failed: ", jwt_obj.reason)
--         ngx.exit(ngx.HTTP_UNAUTHORIZED)
--     end

--     -- Optionally, extract claims (e.g., username)
--     ngx.req.set_header("X-User", jwt_obj.payload.preferred_username)
-- end

-- validate_jwt()



