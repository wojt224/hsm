#!/bin/bash

# Set user and group id to provided values
if [[ -n "${GROUP_ID}" ]]; then
    echo "Update user group id to ${GROUP_ID}"
    groupmod -g "${GROUP_ID}" user
fi
if [[ -n "${USER_ID}" ]]; then
    echo "Update user id to ${USER_ID}"
    usermod -u "${USER_ID}" user
fi

echo "Start services"

cd /src

bash /usr/local/bin/init-softhsm.sh
su -c "/usr/local/bin/init-easyrsa.sh" user

if [ $# -gt 0 ]; then
    exec sudo -iu user "$@"
else
    exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf
fi
