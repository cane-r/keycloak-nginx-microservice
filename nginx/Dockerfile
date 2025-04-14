FROM node:18-alpine AS react-builder
WORKDIR /app

# Copy package.json + lock and install dependencies
COPY react-frontend/package*.json ./
RUN npm install

# Copy rest of React app and build it
COPY react-frontend/ ./
RUN npm run build


FROM openresty/openresty:latest

# Install dependencies
RUN apt-get update && apt-get install -y curl bash build-essential \
    git unzip && \
    # Install LuaRocks and upgrade it
    curl -R -O https://luarocks.github.io/luarocks/releases/luarocks-3.11.1.tar.gz && \
    tar zxpf luarocks-3.11.1.tar.gz && \
    cd luarocks-3.11.1 && \
    ./configure && make && make install && \
    cd .. && rm -rf luarocks-3.11.1.tar.gz && \
    luarocks install lua-resty-http && \
    luarocks install lua-resty-jwt && \
    luarocks install lua-resty-openidc && \
    luarocks install lua-resty-redis && \
    apt-get clean

# Ensure correct Lua module paths
ENV LUA_PATH="/usr/local/share/lua/5.1/?.lua;/usr/local/openresty/lualib/?.lua;;"
ENV LUA_CPATH="/usr/local/lib/lua/5.1/?.so;;"

COPY --from=react-builder /app/build /usr/local/openresty/nginx/html

# Copy custom OpenResty config files
# COPY nginx.conf /etc/nginx/nginx.conf
# COPY --from=nginx:latest /etc/nginx/nginx.conf /nginx.conf
COPY nginx.conf /usr/local/openresty/nginx/conf/nginx.conf
COPY jwt.lua /etc/nginx/jwt.lua
COPY auth.lua /etc/nginx/auth.lua
COPY register.lua /etc/nginx/register.lua
COPY path_config.lua /usr/local/openresty/lualib/path_config.lua
COPY oauth_config.lua /usr/local/openresty/lualib/oauth_config.lua
COPY helpers.lua /usr/local/openresty/lualib/helpers.lua
COPY keycloak-public.pem /etc/nginx/keycloak-public.pem

CMD ["/usr/local/openresty/bin/openresty", "-g", "daemon off;"]
