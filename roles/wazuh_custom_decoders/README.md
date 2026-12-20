# wazuh_custom_decoders

Wazuh 5.0 decoders for devices that log through the syslog relay on siem-prod
(`roles/syslog_relay`): TrueNAS SCALE audit events and vCenter session and
authorization events.

## How it fits the 5.0 engine

- The engine sends every event to each enabled space (standard and custom)
  and each indexes what it decodes. The custom space needs its own root
  decoder: `decoder/homelab-relay/0` only takes events from
  `/var/log/remote/syslog-relay.log`, so the custom space ignores everything
  else.
- Relay lines no child decoder matches stay in the root's `unclassified`
  integration and are not indexed.
- Content is edited in the draft space and promoted draft -> test -> custom.
  The role writes to draft, promotes to test, and promotes to custom only
  with `-e wazuh_custom_decoders_promote_to_custom=true`.

## Layout

- `files/integrations/<title>.yml`: one integration each (created once,
  not updated).
- `files/decoders/<integration title>/*.yml`: decoders, each in the engine
  format. The directory names the integration it belongs to.

## Test before promoting to custom

On siem-prod, with a line from the relay log:

```
set -a; . /etc/wazuh-indexer/export/credentials.env; set +a
L=$(grep -a -m1 ' TNAUDIT_SMB' /var/log/remote/syslog-relay.log)
python3 -c 'import json,sys; print(json.dumps({"space": "test", "queue": 1,
  "location": "/var/log/remote/syslog-relay.log", "event": sys.argv[1]}))' "$L" |
curl -sk -u "admin:$WAZUH_INDEXER_ADMIN_PASSWORD" -H 'Content-Type: application/json' \
  -X POST https://<SIEM_IP>:9200/_plugins/_content_manager/logtest/normalization -d @-
```

The output's `wazuh.integration` should name `truenas` or `vmware-vcenter`.
