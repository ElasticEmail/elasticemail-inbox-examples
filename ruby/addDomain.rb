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
