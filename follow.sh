#!/bin/bash

# Script to follow Twitter users from a text file using curl and OAuth 1.0a (Twitter API v2)

#API KEY KhjC5336t6rI0T44IGJsMthZG
#API SECRET 1uwA03dtuLgXJVyeP1yyMrWYGYm3ytDbHh4FCrlupeFEqBoWvm

# Twitter API credentials (replace with your own)
CONSUMER_KEY="BqRiEM2xZvaO0p4UB99snZK8T"
CONSUMER_SECRET="jjsrnsjgawEAc9tbGOlxi2avnlL13XEq5fcjNFOZyP0wTcnyis"
ACCESS_TOKEN="1908101293693882368-MYvYJanrjMmxjeZttW9KnOffx7JnPK"
ACCESS_TOKEN_SECRET="mMUXn2wNVdXP09bUvej87OIfV3zCN4mt950VLlTOucZIU"
MY_USER_ID="1908101293693882368"

# Check prerequisites
if ! command -v curl &> /dev/null || ! command -v openssl &> /dev/null; then
    echo "Error: curl or openssl is not installed."
    exit 1
fi

# Check input file
if [ $# -ne 1 ]; then
    echo "Usage: $0 <filename>"
    echo "The file should contain one Twitter username per line (with or without @)"
    exit 1
fi

INPUT_FILE="$1"
if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: File '$INPUT_FILE' not found"
    exit 1
fi

# Check credentials
if [ "$CONSUMER_KEY" = "YOUR_CONSUMER_KEY" ] || [ "$CONSUMER_SECRET" = "YOUR_CONSUMER_SECRET" ] || \
   [ "$ACCESS_TOKEN" = "YOUR_ACCESS_TOKEN" ] || [ "$ACCESS_TOKEN_SECRET" = "YOUR_ACCESS_TOKEN_SECRET" ]; then
    echo "Error: Please set your Twitter API credentials"
    exit 1
fi

# Function to URL-encode a string
urlencode() {
    local string="$1"
    printf "%s" "$string" | xxd -p -c1 | while read -r hex; do printf "%%%02X" "0x$hex"; done
}

# Function to generate OAuth 1.0a signature
generate_oauth_signature() {
    local method="$1"
    local url="$2"
    local params="$3"
    local signing_key="${CONSUMER_SECRET}&${ACCESS_TOKEN_SECRET}"
    local base_string="${method}&$(urlencode "$url")&$(urlencode "$params")"
    echo -n "$base_string" | openssl dgst -sha1 -hmac "$signing_key" -binary | openssl enc -base64
}

success_count=0
fail_count=0

echo "Starting to follow users from $INPUT_FILE..."

while IFS= read -r username; do
    [ -z "$username" ] && continue
    username=$(echo "$username" | tr -d '[:space:]')
    username=${username#@}
    
    echo -n "Attempting to follow $username... "
    
    # Direct follow using v1.1 friendships/create
    timestamp=$(date +%s)
    nonce=$(openssl rand -hex 16)
    follow_params="oauth_consumer_key=${CONSUMER_KEY}&oauth_nonce=${nonce}&oauth_signature_method=HMAC-SHA1&oauth_timestamp=${timestamp}&oauth_token=${ACCESS_TOKEN}&oauth_version=1.0&screen_name=${username}"
    follow_url="https://api.twitter.com/1.1/friendships/create.json"
    
    signature=$(generate_oauth_signature "POST" "$follow_url" "$follow_params")
    oauth_header="Authorization: OAuth oauth_consumer_key=\"${CONSUMER_KEY}\",oauth_nonce=\"${nonce}\",oauth_signature=\"${signature}\",oauth_signature_method=\"HMAC-SHA1\",oauth_timestamp=\"${timestamp}\",oauth_token=\"${ACCESS_TOKEN}\",oauth_version=\"1.0\""
    
    response=$(curl -s -X POST \
        -H "$oauth_header" \
        -d "screen_name=${username}" \
        "$follow_url")
    
    # Check if follow was successful (v1.1 returns the user object with "following": true)
    if echo "$response" | grep -q '"following":true'; then
        echo "Success"
        ((success_count++))
    else
        echo "Failed"
        echo "Response: $response"  # Debug output
        ((fail_count++))
    fi
    
    sleep 2  # Respect rate limits
    
done < "$INPUT_FILE"

echo "Process completed!"
echo "Successfully followed: $success_count users"
echo "Failed to follow: $fail_count users"