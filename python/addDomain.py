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
