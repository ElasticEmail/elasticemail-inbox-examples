# Add and verify a custom domain

Adds a domain, prints the DNS records to create, then asks the API to check them. Verification passes once the records are visible in DNS, which can take a while.

**Needs:** `domains:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Python 3.11 or later. From this folder:

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `domains:write` scope |
| `DOMAIN` | the domain to add, e.g. support.example.com |

## Code

```python
import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)

name = os.environ["DOMAIN"]

with elasticemail_inbox.ApiClient(configuration) as client:
    domains = elasticemail_inbox.DomainsApi(client)
    domain = domains.create_domain(create_domain_request=elasticemail_inbox.CreateDomainRequest(name=name)).data

    print(f"Create these DNS records for {domain.name}:")
    for record in domain.dns_records:
        print(f"  {record.type:5} {record.name}  {record.value}")

    checked = domains.verify_domain(domain=domain.id).data
    print(f"Status: {checked.status}")
    for record in checked.dns_records:
        print(f"  {'ok     ' if record.verified else 'missing'} {record.purpose}")
```

## Run

```bash
export INBOX_API_KEY=...
export DOMAIN=...
python3 addDomain.py
```
