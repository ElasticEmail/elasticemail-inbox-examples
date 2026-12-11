# Add and verify a custom domain

Adds a domain, prints the DNS records to create, then asks the API to check them. Verification passes once the records are visible in DNS, which can take a while.

**Needs:** `domains:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Ruby 2.7 or later:

```bash
gem install ElasticEmailInbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `domains:write` scope |
| `DOMAIN` | the domain to add, e.g. support.example.com |

## Code

```ruby
require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

name = ENV.fetch('DOMAIN')

domains = ElasticEmailInbox::DomainsApi.new
domain = domains.create_domain(ElasticEmailInbox::CreateDomainRequest.new(name: name)).data

puts "Create these DNS records for #{domain.name}:"
domain.dns_records.each do |record|
  puts format('  %-5s %s  %s', record.type, record.name, record.value)
end

checked = domains.verify_domain(domain.id).data
puts "Status: #{checked.status}"
checked.dns_records.each do |record|
  puts "  #{record.verified ? 'ok     ' : 'missing'} #{record.purpose}"
end
```

## Run

```bash
export INBOX_API_KEY=...
export DOMAIN=...
ruby addDomain.rb
```
