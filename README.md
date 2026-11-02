# Inbound Lab Result Slice

This is a minimal Rails API for accepting an outside laboratory result, matching
it to a tenant-scoped patient and ordering provider, persisting the result, and
creating a provider review task.

## Setup

On Ubuntu, install Ruby, Bundler, the PostgreSQL client libraries, and build
tools first:

```sh
sudo apt update
sudo apt install -y ruby-full ruby-dev ruby-bundler build-essential libpq-dev postgresql-client
```

Verify the toolchain:

```sh
ruby --version
bundle --version
psql --version
```

Create a PostgreSQL role matching your Linux username so local peer
authentication works without a database password:

```sh
sudo -u postgres createuser --createdb "$USER"
```

If the role already exists, PostgreSQL will report that and you can continue.
The default configuration uses the local PostgreSQL socket. To use TCP
authentication instead, set both `DATABASE_HOST` and `DATABASE_PASSWORD`.

Then install the application dependencies and prepare the test database:

```sh
bundle config set --local path vendor/bundle
bundle install
bin/rails db:create db:migrate
bundle exec rspec
```

The local Bundler path keeps gems inside `vendor/bundle` instead of trying to
write to the system-owned `/var/lib/gems` directory. Do not run
`bundle install` with `sudo`.

RSpec maintains the test schema automatically. If you need to create the test
database separately, run `RAILS_ENV=test bin/rails db:create`.

Start the API server with the project-local Rails executable:

```sh
bin/rails server
```

The server uses Puma and is available at `http://localhost:3000`.

## Complete API example

Create demo tenant, patient, and provider records:

```sh
bin/rails db:seed
```

The seed command prints the tenant ID. Use that ID in the request below:

```sh
curl -X POST http://localhost:3000/api/v1/lab_results \
  -H 'Content-Type: application/json' \
  -H 'X-Tenant-ID: 1' \
  -d '{
    "correlation_id": "CID-99182",
    "vendor": "ACME_LABS",
    "test_number": "CBC-001",
    "resulted_at": "2026-01-15T14:47:00Z",
    "patient": {
      "external_id": "P-1001",
      "first_name": "Jane",
      "last_name": "Doe",
      "date_of_birth": "1985-04-12"
    },
    "provider": {
      "npi": "1234567893",
      "first_name": "Alan",
      "last_name": "Grant"
    },
    "observations": [
      {
        "test_name": "Potassium",
        "loinc_code": "2823-3",
        "value": "6.2",
        "unit": "mmol/L",
        "reference_range": "3.5-5.1",
        "abnormal_flag": "HH"
      },
      {
        "test_name": "Sodium",
        "loinc_code": "2951-2",
        "value": "140",
        "unit": "mmol/L",
        "reference_range": "135-145",
        "abnormal_flag": "N"
      }
    ]
  }'
```

The response contains the persisted lab result, all observations, the matched
patient and provider, and the provider review task. Because the potassium
observation has an `HH` abnormal flag, the task priority is `urgent`.

The endpoint accepts the tenant ID as `business_entity_id` in the body (or in
`X-Tenant-ID`) and accepts the payload directly, under `lab_result`, or under
`data`. A direct JSON body is shaped like:

```json
{
  "business_entity_id": 1,
  "correlation_id": "CID-99182",
  "patient": { "external_id": "PAT-123" },
  "provider": { "npi": "1234567890" },
  "observations": [
    { "test_name": "Glucose", "value": "210", "abnormal_flag": "HH" }
  ]
}
```

`POST /api/v1/lab_results` returns a `{ data, error }` envelope containing the
created result, observations, matched patient and provider, and generated
review task. Abnormal flags other than `N` receive urgent priority; `N`
receives routine priority. The service links a matching pending order by
`test_number`, marks it as having received a response, and accepts unsolicited
results when no order matches. Open review tasks are idempotent.

If no external patient ID is present, matching falls back to case-insensitive
first/last name plus exact date of birth. If no provider NPI is present,
matching falls back to first/last name. Ambiguous and missing matches return a
clear error envelope rather than selecting a record arbitrarily.

In production, a small adapter can parse inbound HL7 using `ruby-hl7` before
passing the normalized hash to this service. Parsing and vendor transport are
intentionally outside this exercise's boundary.

The matching and task collaborators are injected into
`InboundLabResult::Process`, so the service can be unit-tested without a
vendor integration or a full production lookup system.
