#!/bin/bash
# export PS4='$(read time junk < /proc/$$/schedstat; echo "@@@ $time @@@ " )'
# set -x
errors=0
log_file=log.log

# n8n intentionally requires a non-empty task-runner shared secret. Provide a
# deterministic CI-only value so compose validation can render every included
# service without weakening production defaults.
export N8N_RUNNERS_AUTH_TOKEN="${N8N_RUNNERS_AUTH_TOKEN:-ci-n8n-runner-token}"
# The same applies to the secrets that have no default value.
export BITWARDEN_ADMIN_TOKEN="${BITWARDEN_ADMIN_TOKEN:-ci-bitwarden-admin-token}"
export DISCOURSE_POSTGRES_PASSWORD="${DISCOURSE_POSTGRES_PASSWORD:-ci-discourse-db-password}"
export JITSI_JICOFO_AUTH_PASSWORD="${JITSI_JICOFO_AUTH_PASSWORD:-ci-jitsi-jicofo-password}"
export JITSI_JVB_AUTH_PASSWORD="${JITSI_JVB_AUTH_PASSWORD:-ci-jitsi-jvb-password}"
export MUMBLE_SUPERUSER_PASSWORD="${MUMBLE_SUPERUSER_PASSWORD:-ci-mumble-password}"
export PAPERLESS_NGX_SECRET_KEY="${PAPERLESS_NGX_SECRET_KEY:-ci-paperless-secret-key}"
export PEERTUBE_DB_PASSWORD="${PEERTUBE_DB_PASSWORD:-ci-peertube-db-password}"
export SIYUAN_ACCESS_AUTH_CODE="${SIYUAN_ACCESS_AUTH_CODE:-ci-siyuan-auth-code}"
export STIRLING_PDF_ADMIN_PASSWORD="${STIRLING_PDF_ADMIN_PASSWORD:-ci-stirling-pdf-password}"
export WORDPRESS_DB_PASSWORD="${WORDPRESS_DB_PASSWORD:-ci-wordpress-db-password}"

GREEN="\e[32m"
RED="\e[31m"
WHITE="\e[0m"

test ()
{
    tmp=$({ $@ 2>&1; echo $? > /tmp/PIPESTATUS; } | tee $log_file)
    rt=$(cat /tmp/PIPESTATUS)
    if [[ $rt -ne 0 ]]; then
        echo -e "[${RED}X${WHITE}] " "$@" ": " "$rt"
        echo "$tmp"
        ((errors += 1))
        return
    fi
    echo -e "[${GREEN}V${WHITE}] " "$@"
}

test docker-compose config -q
# testing the optional files, which COMPOSE_FILE turns on.
test docker-compose -f docker-compose.yml -f compose.logs-in-ram.yml config -q

# testing docker-compose.yml files
file=$(mktemp)
docker-compose config > "$file" 2>$log_file
test diff test_config.yml "$file"
mv "$file" test_config.yml

# testing environment variables.
grep '${' ./**/docker-compose.*.yml \
    | sed "s/.*\${\(.*\)}.*/\1/g" \
    | cut -d":" -f 1 \
    | sort -u \
    | xargs -I % echo "%=" \
    | sort \
    >> .env.generated
test diff .env.default .env.generated
mv .env.generated .env.default

git diff | tee patch.patch

[ $errors -gt 0 ] && echo "There were $errors errors found" && exit 1

exit 0
# vim: set expandtab
