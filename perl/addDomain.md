# Add and verify a custom domain

Adds a domain, prints the DNS records to create, then asks the API to check them. Verification passes once the records are visible in DNS, which can take a while.

**Needs:** `domains:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Perl 5.10 or later with [cpanm](https://metacpan.org/pod/App::cpanminus). The Inbox Perl SDK installs from its repository. From this folder:

```bash
git clone https://github.com/ElasticEmail/elasticemail-inbox-perl.git
(cd elasticemail-inbox-perl && cpanm --installdeps .)
```

`verifyWebhook.pl` also needs `cpanm HTTP::Daemon`.

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `domains:write` scope |
| `DOMAIN` | the domain to add, e.g. support.example.com |

## Code

```perl
use strict;
use warnings;

use ElasticEmailInbox::ApiClient;
use ElasticEmailInbox::DomainsApi;
use ElasticEmailInbox::Object::CreateDomainRequest;

my $api_key = $ENV{INBOX_API_KEY} or die "Set INBOX_API_KEY to an Elastic Email Inbox API key.\n";
my $client = ElasticEmailInbox::ApiClient->new(access_token => $api_key);

my $name = $ENV{DOMAIN} or die "Set DOMAIN.\n";

my $domains = ElasticEmailInbox::DomainsApi->new($client);
my $domain = $domains->create_domain(
    create_domain_request => ElasticEmailInbox::Object::CreateDomainRequest->new(name => $name),
)->data;

printf "Create these DNS records for %s:\n", $domain->name;
for my $record (@{ $domain->dns_records }) {
    printf "  %-5s %s  %s\n", $record->type, $record->name, $record->value // q();
}

my $checked = $domains->verify_domain(domain => $domain->id)->data;
printf "Status: %s\n", $checked->status;
for my $record (@{ $checked->dns_records }) {
    printf "  %s %s\n", $record->verified ? 'ok     ' : 'missing', $record->purpose;
}
```

## Run

```bash
export INBOX_API_KEY=...
export DOMAIN=...
perl -Ielasticemail-inbox-perl/lib addDomain.pl
```
