#!/bin/bash
set -euo pipefail

if [[ "${REPLICATION_ROLE:-}" == "leader" ]]; then

    OPTIONAL_CRON_VARS=(
        AWS_ACCESS_KEY_ID
        AWS_SECRET_ACCESS_KEY
        AWS_REGION
        SOLR_S3_ENDPOINT
        SOLR_S3_BUCKET
        AWS_CONTAINER_CREDENTIALS_RELATIVE_URI
    )
    for var in "${OPTIONAL_CRON_VARS[@]}"; do
        if [ -n "${!var-}" ]; then
            echo "$var=\"${!var}\"" >> /etc/environment
        fi
    done

    cron
else
    rm -rf /etc/cron.d/leader-backup.cron /opt/solr/arclight/leader-backup.py
fi

# Remove lock file. This can stick around if solr was not shut down properly.
if [ -f "/var/solr/data/arclight/data/index/write.lock" ]; then
    rm /var/solr/data/arclight/data/index/write.lock
fi

init-var-solr
chown -R solr:solr /var/solr

# We have to move this into place after init-var-solr, so initialization
# doesn't overwrite our custom log4j2 configuration
# mv "/opt/solr/server/solr/configsets/arclight/conf/log4j2.xml" "/var/solr/log4j2.xml"
# chown solr:solr /var/solr/log4j2.xml

exec gosu solr bash /opt/solr/arclight/cinco-docker-entrypoint.sh
