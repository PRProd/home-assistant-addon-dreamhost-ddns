#!/usr/bin/with-contenv bashio
# No overlapping invocations; /data survives add-on restarts.
set +x
bashio::config.require 'api_key'
bashio::config.require 'dns_record'
export DREAMHOST_API_KEY="$(bashio::config 'api_key')"
record="$(bashio::config 'dns_record')"
interval="$(bashio::config 'interval')"
level="$(bashio::config 'log_level')"
mode="$(bashio::config 'ip_mode')"
args=(--record "$record" --log-level "$level" --state-dir /data/dreamhost-ddns)
case "$mode" in
    both) ;;
    ipv4) args+=(--ipv4-only) ;;
    ipv6) args+=(--ipv6-only) ;;
    *) bashio::log.error 'Invalid IP mode'; exit 1 ;;
esac
if bashio::config.true 'verify_dns'; then args+=(--verify-dns); fi
if bashio::config.has_value 'dns_zone'; then args+=(--zone "$(bashio::config 'dns_zone')"); fi
unset DNS_ZONE
bashio::log.info "Starting DreamHost DDNS updater: record=$record interval=${interval}s mode=$mode"
child=''
stop() {
    if [[ -n "$child" ]]; then kill -TERM "$child" 2>/dev/null || true; wait "$child" 2>/dev/null || true; fi
    exit 0
}
trap stop TERM INT
while true; do
    /usr/bin/dreamhost-ddns "${args[@]}" &
    child=$!
    if wait "$child"; then
        bashio::log.info 'DDNS invocation completed'
    else
        status=$?
        bashio::log.error "DDNS invocation failed (exit $status); see preceding details. Retained mutation markers require review."
    fi
    child=''
    sleep "$interval" &
    child=$!
    wait "$child" || true
    child=''
done
