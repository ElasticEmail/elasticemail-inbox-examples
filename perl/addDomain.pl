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
