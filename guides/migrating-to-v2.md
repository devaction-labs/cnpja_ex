# Migrating to API v2

`cnpja_ex` 0.3.0 adds support for the CNPJá **API v2** in the `Cnpja.V2` namespace.
The v1 functions in `Cnpja` keep working side by side with v2, but they are deprecated.

## Why migrate

- API v2 is the actively developed version of the CNPJá API.
- One consistent model: establishments and individuals absorb the old `/rfb`, `/simples`,
  `/ccc` and `/suframa` endpoints, selected via `expand`.
- Cleaner responses: codes are `{code, label}` strings, phones are E.164, countries are
  ISO 3166 alpha-2, and field names are descriptive (`trade_name`, `legal_name`, `partners`, ...).
- Cursor-based pagination and structured errors with a `trace_id`.

## SDK timeline

- **0.3.0** — `Cnpja.V2` is added; v1 (`Cnpja`) is marked as deprecated in the documentation
  (no compile-time warnings are emitted).
- **until 2026-12-31** — v1 remains supported by this SDK.
- **after 2026-12-31** — v1 is removed. The planned 1.0.0 release ships with v2 only.

The official guide for the API changes is at
<https://cnpja.com/docs/api/migration/cnpja-v1>.

## What changes at the HTTP level

| Topic | v1 | v2 |
|---|---|---|
| Base URL | `https://api.cnpja.com/...` | `https://api.cnpja.com/v2/...` |
| Authentication | `Authorization` header | Same key, same header |
| Cache age (`maxAge`) | integer, in days | string with unit: `"45d"`, from `"5m"` up to `"1y"` (pattern `^\d{1,3}[ywdhm]$`) |
| Optional data | boolean flags (`simples: true`, `suframa: true`, `geocoding: true`) | `expand` list |
| Partial success | not applicable | HTTP `206` is a successful (partial) response |
| Unknown query parameters | ignored | rejected with HTTP `400` |
| Language | Portuguese | Optional `Accept-Language: en-US` (SDK option `:accept_language`) |

In the SDK, `max_age:` accepts an integer (interpreted as **days**, so `max_age: 45` is sent as
`"45d"`) or a string with unit (`max_age: "12h"`).

## Functions

| v1 (`Cnpja`) | v2 (`Cnpja.V2`) |
|---|---|
| `get_office/2` | `get_establishment/2` |
| `search_offices/1` | `search_establishments/1` |
| `get_office_map/2` | `get_establishment_map/2` |
| `get_office_street_view/2` | `get_establishment_street_view/2` |
| `get_rfb/2` | `get_establishment/2` (RFB data is part of the establishment); CPF: `get_individual/2` |
| `get_simples/2` | `get_establishment/2` with `expand: ["company.taxRegime"]` |
| `get_ccc/3` | `get_establishment/2` with `expand: ["stateRegistry"]` and `state_registry_states:`; CPF: `get_individual/2` |
| `get_suframa/2` | `get_establishment/2` with `expand: ["suframa"]`; CPF: `get_individual/2` |
| `get_rfb_certificate/2` | `get_establishment_dossier/2` with `certificates: ["RFB_REGISTRATION"]` |
| `get_simples_certificate/2` | `get_establishment_dossier/2` with `certificates: ["SIMPLES_NACIONAL_OPTION"]` |
| `get_ccc_certificate/2` | `get_establishment_dossier/2` with `certificates: ["CCC_REGISTRATIONS"]` |
| `get_suframa_certificate/2` | `get_establishment_dossier/2` with `certificates: ["SUFRAMA_REGISTRATION"]` |
| (CPF certificates) | `get_individual_dossier/2` |
| `get_company/2` | `get_company/2` |
| `get_person/2` | `get_person/2` |
| `search_persons/1` | `search_people/1` |
| `get_zip/2` | `get_postal_code/2` (new: `search_postal_codes/1`) |
| `create_list/2` | `create_list/2` |
| `search_lists/1` | `search_lists/1` |
| `get_list/2` | `get_list/2` |
| `update_list/3` | `update_list/3` |
| `delete_list/2` | `delete_list/2` |
| `get_credit/1` | removed in v2 |
| `create_list_export/3`, `search_list_exports/2`, `get_list_export/3` | removed in v2 |

The dossier is a PDF returned as a binary. `certificates` accepts any combination of
`RFB_REGISTRATION`, `RFB_PARTNERS`, `SIMPLES_NACIONAL_OPTION`, `CCC_REGISTRATIONS` and
`SUFRAMA_REGISTRATION`, and takes `max_age:` as well.

### Lists

Lists changed shape in v2. Per the OpenAPI spec:

- `create_list/2` takes `name`, `type` (currently only `"ESTABLISHMENT"`) and `items`
  (v1: `title`, `description`, `limit`, `query`, `items`).
- `update_list/3` takes `name`, `items` and `operation` (`"ADD"`, `"REMOVE"` or `"REPLACE"`).
- `search_lists/1` supports `cursor`, `limit`, `search`, `sort` (`createdAt`, `updatedAt`,
  `name`, `size`) and `order` (`ASC`, `DESC`).
- Lists can be used as a filter in `search_establishments/1` (`lists.some` / `lists.none`).

## Options

Query options are atoms derived from the API parameter name in snake_case
(`"company.taxRegime.view"` becomes `:company_tax_regime_view`). String keys are sent as-is.
Lists are joined with commas.

| v1 option | v2 option |
|---|---|
| `max_age: 45` (days) | `max_age: 45` (days, sent as `"45d"`) or `max_age: "45d"` |
| `max_stale:` | removed |
| `strategy:` | removed (use `max_age`) |
| `simples: true` | `expand: ["company.taxRegime"]` |
| `simples_history: true` | `expand: ["company.taxRegime"], company_tax_regime_view: "DETAILED"` |
| `registrations: "BR"` / `"ALL"` / UF list | `expand: ["stateRegistry"], state_registry_states: ["ORIGIN"]` (also `"ALL"` or UFs) |
| `registrations_source:` | removed |
| `suframa: true` | `expand: ["suframa"]` |
| `geocoding: true` | `expand: ["address.coordinates"]` |
| `links: "RFB_CERTIFICATE,..."` | removed; use `get_establishment_dossier/2` |
| (none) | `company_tax_regime_max_age:`, `state_registry_max_age:`, `suframa_max_age:` |
| (none) | `state_registry_view: "SUMMARY"` or `"DETAILED"` |
| `get_office_map/2` extra options (`pages`, `fov`, ...) | `get_establishment_map/2` only accepts `type: "ROADMAP"` (default), `"TERRAIN"`, `"SATELLITE"` or `"HYBRID"`; street view takes no options |

`expand` accepts `address.coordinates`, `company.taxRegime`, `stateRegistry` and `suframa`.

SDK options (`:api_key`, `:base_url`, `:receive_timeout`) are unchanged, and `:accept_language`
(for example `"en-US"`) is new.

### Search filters (`search_establishments/1`)

A selection of the most common renames (confirm the full list in the
[API reference](https://cnpja.com/docs/api/reference)):

| v1 option | v2 option |
|---|---|
| `alias_in` | `trade_name_some` (`trade_name_none` for exclusion) |
| `names_in` / `names_nin` | `names_some` / `names_none` |
| `company_name_in` | `company_legal_name_some` |
| `founded_gte` / `founded_lte` | `incorporation_date_gte` / `incorporation_date_lte` |
| `equity_gte` / `equity_lte` | `company_share_capital_gte` / `company_share_capital_lte` |
| `legal_nature_in` | `company_legal_nature_code_in` |
| `size_in` | `company_size_code_in` |
| `status_in` | `status_code_in` |
| `reason_in` | `status_reason_code_in` |
| `state_in` | `address_state_in` |
| `zip_in` | `address_postal_code_in` |
| `country_in` | `address_country_code_in` |
| `main_activity_in` | `primary_activity_code_in` |
| `side_activity_in` | `secondary_activities_code_some` |
| `activity_in` | `economic_activities_code_some` |
| `simples_since_gte` | `company_tax_regime_simples_nacional_start_date_gte` |
| `simei_since_gte` | `company_tax_regime_simei_start_date_gte` |
| `simples_optant: true` | `company_tax_regime_type_code_in: ["SIMPLES_NACIONAL", "SIMPLES_NACIONAL_HYBRID", "SIMPLES_NACIONAL_SIMEI"]` |
| `simei_optant: true` | `company_tax_regime_type_code_in: ["SIMPLES_NACIONAL_SIMEI"]` |
| `head_eq: true` / `false` | `type_code_in: ["HEAD"]` / `["BRANCH"]` |
| `has_phone: true` / `false` | `phones_gte: 1` / `phones_lte: 0` |
| `has_email: true` / `false` | `emails_gte: 1` / `emails_lte: 0` |
| `phone_area_in` / `phone_area_nin` | `phones_area_some` / `phones_area_none` |
| `tax_id_nin` | `lists_none` (exclude CNPJs saved in a list) |

Notes: code filters take string codes (for example `status_code_in: ["ACTIVE"]`, `type_code_in: ["HEAD"]`),
multi-valued fields use `_some`/`_none` instead of `_in`/`_nin`, and the API now rejects unknown
filters with HTTP 400. The SDK catches unknown atom keys earlier by raising `ArgumentError`. String keys are
sent as-is, which lets you use parameters added to the API after this release.

For `search_people/1`: `person_country_in` becomes `domicile_country_code_in`, `age_in`
becomes `age_group_in`, `name_in`/`name_nin` become `legal_name_in`/`legal_name_nin`; new
`participations_gte`/`participations_lte`.

## Struct fields

| v1 | v2 |
|---|---|
| `Cnpja.Office` | `Cnpja.V2.Establishment` |
| `office.tax_id` | `establishment.tax_id` |
| `office.alias` | `establishment.trade_name` |
| `office.founded` | `establishment.incorporation_date` |
| `office.head` (boolean) | `establishment.type` (`Cnpja.V2.Code`, `"HEAD"` or `"BRANCH"`) |
| `office.status.text` | `establishment.status.label` |
| `office.status.id` (integer) | `establishment.status.code` (string) |
| `office.status_date` | `establishment.status_date` |
| `office.reason` | `establishment.status_reason` |
| `office.special` / `special_date` | `establishment.special_status` / `special_status_date` |
| `office.main_activity` | `establishment.primary_activity` |
| `office.side_activities` | `establishment.secondary_activities` |
| `office.address.zip` | `establishment.address.postal_code` |
| `office.address.city` | `establishment.address.city` |
| `office.address.country.id` | `establishment.address.country.code` (ISO alpha-2) |
| `office.phones` (`area` + `number`) | `establishment.phones` (E.164 number) |
| `office.company.name` | `establishment.company.legal_name` |
| `office.company.equity` | `establishment.company.share_capital` |
| `office.company.nature` | `establishment.company.legal_nature` |
| `office.company.size` | `establishment.company.size` |
| `office.company.members` | `establishment.company.partners` |
| `office.company.simples` / `simei` | `establishment.company.tax_regime` (requires `expand: ["company.taxRegime"]`) |
| `office.registrations` | `establishment.state_registry` (requires `expand: ["stateRegistry"]`) |
| `office.suframa` | `establishment.suframa` (requires `expand: ["suframa"]`) |
| `Cnpja.Zip` | `Cnpja.V2.PostalCode` |
| `Cnpja.OfficeSearch`, `Cnpja.PersonSearch`, `Cnpja.CnpjListPage` | `Cnpja.V2.Page` |

All code-like fields are `Cnpja.V2.Code` structs with `code` and `label`. Fields not listed
here follow the same camelCase to snake_case conversion; check each struct's documentation.

## Pagination

| v1 | v2 |
|---|---|
| `token:` option | `cursor:` option |
| `page.next` | `page.next_cursor` |
| `page.count` | `page.total` |
| `page.limit` | `page.limit` |
| `page.records` | `page.records` |

Pass `next_cursor` as `cursor:` to fetch the next page; when `next_cursor` is `nil` there are
no more pages.

## Errors

`Cnpja.Error` is shared by both versions. In v2:

- `code` is a string (v1: integer), for example `"ESTABLISHMENT_NOT_FOUND"`;
- `trace_id` carries the request trace id (include it when contacting CNPJá support);
- `errors` carries per-field validation errors (`code`, `field`, `message`);
- `status` and `message` are unchanged. HTTP 206 is a successful partial response, not an error.

```elixir
case Cnpja.V2.get_establishment("37335118000180") do
  {:ok, establishment} -> establishment
  {:error, %Cnpja.Error{status: 400, errors: errors}} -> {:invalid, errors}
  {:error, %Cnpja.Error{status: 404, trace_id: trace_id}} -> {:not_found, trace_id}
  {:error, %Cnpja.Error{} = error} -> {:error, error}
end
```

## Before and after

### Establishment with Simples Nacional

```elixir
# v1
{:ok, office} = Cnpja.get_office("37335118000180", simples: true, max_age: 45)
office.alias
office.company.name
office.company.simples.optant

# v2
{:ok, establishment} =
  Cnpja.V2.get_establishment("37335118000180",
    expand: ["company.taxRegime"],
    max_age: "45d"
  )

establishment.trade_name
establishment.company.legal_name
establishment.company.tax_regime
```

### State registrations (CCC)

```elixir
# v1
{:ok, ccc} = Cnpja.get_ccc("37335118000180", "ALL")

# v2
{:ok, establishment} =
  Cnpja.V2.get_establishment("37335118000180",
    expand: ["stateRegistry"],
    state_registry_states: ["ALL"]
  )

establishment.state_registry
```

### Certificates

```elixir
# v1
{:ok, pdf} = Cnpja.get_rfb_certificate("37335118000180")

# v2
{:ok, pdf} =
  Cnpja.V2.get_establishment_dossier("37335118000180",
    certificates: ["RFB_REGISTRATION", "RFB_PARTNERS"]
  )

File.write!("dossier.pdf", pdf)
```

### Search with pagination

```elixir
# v1
{:ok, page} = Cnpja.search_offices(state_in: "SP", status_in: 2, limit: 50)
{:ok, next} = Cnpja.search_offices(state_in: "SP", status_in: 2, limit: 50, token: page.next)

# v2
{:ok, page} =
  Cnpja.V2.search_establishments(address_state_in: ["SP"], status_code_in: ["ACTIVE"], limit: 50)

{:ok, next} =
  Cnpja.V2.search_establishments(
    address_state_in: ["SP"],
    status_code_in: ["ACTIVE"],
    limit: 50,
    cursor: page.next_cursor
  )
```


### English responses

```elixir
Cnpja.V2.get_establishment("37335118000180", accept_language: "en-US")
```

### Lists

```elixir
# v1
{:ok, list} = Cnpja.create_list(title: "Clients", items: ["37335118000180"])

# v2
{:ok, list} =
  Cnpja.V2.create_list(name: "Clients", type: "ESTABLISHMENT", items: ["37335118000180"])

{:ok, list} = Cnpja.V2.update_list(list.id, items: ["07526557000100"], operation: "ADD")
```

## Migration checklist

1. Replace each v1 call using the function table above.
2. Convert `maxAge`-style options and boolean flags into `expand` entries.
3. Update struct field accesses (trade name, legal name, partners, status, ...).
4. Switch pagination from `token`/`next`/`count` to `cursor`/`next_cursor`/`total`.
5. Handle `code` as a string and use `trace_id` in logs.
6. Remove usages of `get_credit/1` and list export, which have no v2 equivalent.
7. Remove v1 usage before 2026-12-31.
