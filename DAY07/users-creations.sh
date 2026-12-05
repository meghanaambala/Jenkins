#!/bin/bash

# =============================================
# Jenkins Multiple User Creation - Shell Script
# =============================================

JENKINS_URL="http://3.107.199.246:8080"

ADMIN_USER="admin"
ADMIN_TOKEN="e4940453303b4ea6b8e66d5a9f953ac6"

COOKIE_JAR="/tmp/jenkins-cookies.txt"
RESPONSE_FILE="/tmp/jenkins-user-response.txt"

# username|password|fullname|email
USERS=(
"rrkkd|Dev@12345|Dev User 1|rrd1@gmail.com"
"rrkkd1|Dev@12345|Dev User 2|rrd2@gmail.com"
"rrkkd2|Dev@12345|Dev User 3|rrd3@gmail.com"
"rrkkd3|Dev@12345|Dev User 4|rrd4@gmail.com"
"rrkkd4|Dev@12345|Dev User 5|rrd5@gmail.com"
)

echo "======================================"
echo "      Creating Jenkins Users"
echo "======================================"

# Step 1: Fetch Jenkins crumb and session cookie

CRUMB_RESPONSE=$(curl -s \
    --connect-timeout 10 \
    --max-time 30 \
    -u "$ADMIN_USER:$ADMIN_TOKEN" \
    -c "$COOKIE_JAR" \
    "$JENKINS_URL/crumbIssuer/api/json")

CRUMB_FIELD=$(echo "$CRUMB_RESPONSE" | jq -r '.crumbRequestField // empty')
CRUMB_VALUE=$(echo "$CRUMB_RESPONSE" | jq -r '.crumb // empty')

if [ -z "$CRUMB_FIELD" ] || [ -z "$CRUMB_VALUE" ]; then
    echo "ERROR: Could not retrieve Jenkins crumb."
    echo "$CRUMB_RESPONSE"
    exit 1
fi

echo "Jenkins crumb retrieved successfully."

# Step 2: Create users

for ENTRY in "${USERS[@]}"
do

    IFS='|' read -r USERNAME PASSWORD FULLNAME EMAIL <<< "$ENTRY"

    echo
    echo "Creating user: $USERNAME"

    HTTP_CODE=$(curl -s \
        -o "$RESPONSE_FILE" \
        -w "%{http_code}" \
        --connect-timeout 10 \
        --max-time 30 \
        -u "$ADMIN_USER:$ADMIN_TOKEN" \
        -b "$COOKIE_JAR" \
        -c "$COOKIE_JAR" \
        -H "$CRUMB_FIELD: $CRUMB_VALUE" \
        -X POST \
        "$JENKINS_URL/securityRealm/createAccountByAdmin" \
        --data-urlencode "username=$USERNAME" \
        --data-urlencode "password1=$PASSWORD" \
        --data-urlencode "password2=$PASSWORD" \
        --data-urlencode "fullname=$FULLNAME" \
        --data-urlencode "email=$EMAIL")

    if [ "$HTTP_CODE" = "200" ] || \
       [ "$HTTP_CODE" = "302" ] || \
       [ "$HTTP_CODE" = "303" ]; then

        echo "SUCCESS: $USERNAME created"

    else

        echo "FAILED: $USERNAME"
        echo "HTTP Status: $HTTP_CODE"
        cat "$RESPONSE_FILE"

    fi

    echo "--------------------------------------"

done

rm -f "$COOKIE_JAR" "$RESPONSE_FILE"

echo
echo "======================================"
echo "        User Creation Finished"
echo "======================================"
