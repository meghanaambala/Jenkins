#!/bin/bash

# =============================================
# Jenkins Multiple User Creation - Shell Script
# =============================================

JENKINS_URL="http://3.107.199.246:8080"

ADMIN_USER="admin"
ADMIN_TOKEN="e4940453303b4ea6b8e66d5a9f953ac6"

# username|password|fullname|email
USERS=(
"rrkkd|Dev@12345|Dev User 1|rrd1@gmail.com"
"rrkkd1|Dev@12345|Dev User 2|rrd2@gmail.com"
"rrkkd2|Dev@12345|Dev User 3|rrd3@gmail.com"
"rrkkd3|Dev@12345|Dev User 4|rrd4@gmail.com"
"rrkkd4|Dev@12345|Dev User 5|rrd5@gmail.com"
"rrkkd5|Dev@12345|Dev User 6|rrd6@gmail.com"
"rrkkd6|Dev@12345|Dev User 7|rrd7@gmail.com"
"rrkkd7|Dev@12345|Dev User 8|rrd8@gmail.com"
"rrkkd8|Dev@12345|Dev User 9|rrd9@gmail.com"
"rrkkd9|Dev@12345|Dev User 10|rrd10@gmail.com"
)

)

echo "======================================"
echo "      Creating Jenkins Users"
echo "======================================"

for ENTRY in "${USERS[@]}"
do

    IFS='|' read -r USERNAME PASSWORD FULLNAME EMAIL <<< "$ENTRY"

    echo
    echo "Creating user: $USERNAME"

    HTTP_CODE=$(curl -s \
        -o /tmp/jenkins-user-response.txt \
        -w "%{http_code}" \
        --connect-timeout 10 \
        --max-time 30 \
        -u "$ADMIN_USER:$ADMIN_TOKEN" \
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

        cat /tmp/jenkins-user-response.txt

    fi

    echo "--------------------------------------"

done

rm -f /tmp/jenkins-user-response.txt

echo
echo "======================================"
echo "        User Creation Finished"
echo "======================================"
