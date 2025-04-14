local http = require "resty.http"
local cjson = require "cjson"

ngx.req.read_body()
local body_data = ngx.req.get_body_data()
if not body_data then
    ngx.status = 400
    ngx.say("Missing request body")
    return
end

local ok, payload = pcall(cjson.decode, body_data)
if not ok or not payload.username or not payload.password then
    ngx.status = 400
    ngx.say("Invalid JSON or missing fields")
    return
end

local username = payload.username
local password = payload.password

local httpc = http.new()
local token_res, token_err = httpc:request_uri("http://keycloak:8080/realms/master/protocol/openid-connect/token", {
    method = "POST",
    body = ngx.encode_args({
        grant_type = "password",
        client_id = "admin-cli",
        username = "admin",
        password = "admin"
    }),
    headers = {
        ["Content-Type"] = "application/x-www-form-urlencoded"
    }
})

if not token_res or token_res.status ~= 200 then
    ngx.status = 500
    ngx.say("Failed to get admin token: ", token_err or token_res.body)
    return
end

local token_data = cjson.decode(token_res.body)
local access_token = token_data.access_token

-- Create user
local create_res, create_err = httpc:request_uri("http://keycloak:8080/admin/realms/realm/users", {
    method = "POST",
    body = cjson.encode({
        username = username,
        enabled = true,
        credentials = {
            {
                type = "password",
                value = password,
                temporary = false
            }
        }
    }),
    headers = {
        ["Authorization"] = "Bearer " .. access_token,
        ["Content-Type"] = "application/json"
    }
})

if not create_res or create_res.status >= 300 then
    ngx.status = create_res and create_res.status or 500
    ngx.say("Failed to create user: ", create_res and create_res.body or create_err)
    return
end

ngx.status = 201
ngx.say("User created successfully")
