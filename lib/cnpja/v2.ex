defmodule Cnpja.V2 do
  @moduledoc """
  Client for the CNPJá **API v2** (`/v2/...`).

  v2 lives side by side with the v1 functions in `Cnpja`, which keep working until
  2026-12-31 and are removed after that date. See the
  [migration guide](migrating-to-v2.md) for the function and field mapping.

  ## Configuration

      config :cnpja_ex,
        api_key: "your-api-key",
        receive_timeout: 30_000,
        accept_language: "en-US"   # optional

  The key is sent in the `Authorization` header as-is (no `Bearer` prefix). Every function
  also accepts the SDK options `:api_key`, `:base_url`, `:receive_timeout` and
  `:accept_language` per call; they are never sent in the query string. When
  `:accept_language` is not set, no `Accept-Language` header is sent.

  ## Example

      {:ok, establishment} =
        Cnpja.V2.get_establishment("37335118000180",
          expand: ["company.taxRegime", "suframa"],
          max_age: 45
        )

      establishment.trade_name
      establishment.company.tax_regime

  ## Query options

  Query options are atoms derived from the API parameter name in snake_case, with `.`
  replaced by `_`: `"maxAge"` is `:max_age`, `"company.taxRegime.view"` is
  `:company_tax_regime_view`, `"stateRegistry.states"` is `:state_registry_states`.

    * A **string** key is sent literally (escape hatch), e.g. `{"company.legalName.some", "x"}`.
    * An **unknown atom** key raises `ArgumentError`, because v2 rejects unknown query
      parameters with HTTP 400, so failing early is better.
    * **List** values are joined with commas; **atom** values are converted to strings.
    * `nil` values are dropped.

  ### `expand`

  Optional data is requested with `expand` (a list), e.g. `expand: ["company.taxRegime"]`.
  Each expanded group has its own sub-options (`company_tax_regime_view`,
  `state_registry_states`, ...) and its own `max_age` (`company_tax_regime_max_age`,
  `state_registry_max_age`, `suframa_max_age`).

  ### `max_age`

  Maximum cache age. An integer is interpreted as **days** and sent as `"45d"`; a string
  is sent as is and must match `^\\d{1,3}[ywdhm]$` (`"5m"` up to `"1y"`). The same applies to
  every `*_max_age` option.

  ## Partial responses (HTTP 206)

  Establishment, individual and dossier endpoints may answer `206` when part of the
  requested data could not be obtained. It is a **successful** response: the body is
  returned as `{:ok, result}`.

  ## Errors

  Failures return `{:error, %Cnpja.Error{}}`; branch on `code` (for instance
  `"ESTABLISHMENT_NOT_FOUND"`) and use `trace_id` in logs. See `Cnpja.Error`.
  """

  alias Cnpja.Client
  alias Cnpja.V2.Company
  alias Cnpja.V2.Establishment
  alias Cnpja.V2.Individual
  alias Cnpja.V2.List, as: CnpjList
  alias Cnpja.V2.Page
  alias Cnpja.V2.Person
  alias Cnpja.V2.PostalCode

  @sdk_keys [:api_key, :base_url, :receive_timeout, :accept_language]

  # Generated from the CNPJá v2 OpenAPI spec (every query parameter of every operation).
  # Rule: camelCase -> snake_case and "." -> "_". To regenerate, with the spec in v2.json:
  #
  #     jq -r '[.paths[][]|.parameters[]?|select(.in=="query")|.name]|unique[]
  #       |"\(gsub("(?<a>[a-z0-9])(?<b>[A-Z])";"\(.a)_\(.b)")|ascii_downcase|gsub("\\.";"_")): \"\(.)\","' v2.json
  #
  # No two parameter names collide on the same atom.
  @param_map %{
    address_country_code_in: "address.country.code.in",
    address_country_code_nin: "address.country.code.nin",
    address_details_in: "address.details.in",
    address_details_nin: "address.details.nin",
    address_district_in: "address.district.in",
    address_district_nin: "address.district.nin",
    address_municipality_in: "address.municipality.in",
    address_municipality_nin: "address.municipality.nin",
    address_number_in: "address.number.in",
    address_number_nin: "address.number.nin",
    address_postal_code_gte: "address.postalCode.gte",
    address_postal_code_in: "address.postalCode.in",
    address_postal_code_lte: "address.postalCode.lte",
    address_state_in: "address.state.in",
    address_street_in: "address.street.in",
    address_street_nin: "address.street.nin",
    age_group_in: "ageGroup.in",
    certificates: "certificates",
    company_id_in: "company.id.in",
    company_legal_name_none: "company.legalName.none",
    company_legal_name_some: "company.legalName.some",
    company_legal_nature_code_in: "company.legalNature.code.in",
    company_legal_nature_code_nin: "company.legalNature.code.nin",
    company_share_capital_gte: "company.shareCapital.gte",
    company_share_capital_lte: "company.shareCapital.lte",
    company_size_code_in: "company.size.code.in",
    company_tax_regime_max_age: "company.taxRegime.maxAge",
    company_tax_regime_regular_cbs_start_date_gte: "company.taxRegime.regularCbsStartDate.gte",
    company_tax_regime_regular_cbs_start_date_lte: "company.taxRegime.regularCbsStartDate.lte",
    company_tax_regime_regular_ibs_start_date_gte: "company.taxRegime.regularIbsStartDate.gte",
    company_tax_regime_regular_ibs_start_date_lte: "company.taxRegime.regularIbsStartDate.lte",
    company_tax_regime_simei_start_date_gte: "company.taxRegime.simeiStartDate.gte",
    company_tax_regime_simei_start_date_lte: "company.taxRegime.simeiStartDate.lte",
    company_tax_regime_simples_nacional_start_date_gte:
      "company.taxRegime.simplesNacionalStartDate.gte",
    company_tax_regime_simples_nacional_start_date_lte:
      "company.taxRegime.simplesNacionalStartDate.lte",
    company_tax_regime_type_code_in: "company.taxRegime.type.code.in",
    company_tax_regime_view: "company.taxRegime.view",
    cursor: "cursor",
    domicile_country_code_in: "domicileCountry.code.in",
    domicile_country_code_nin: "domicileCountry.code.nin",
    economic_activities_code_none: "economicActivities.code.none",
    economic_activities_code_some: "economicActivities.code.some",
    emails_address_none: "emails.address.none",
    emails_address_some: "emails.address.some",
    emails_domain_none: "emails.domain.none",
    emails_domain_some: "emails.domain.some",
    emails_gte: "emails.gte",
    emails_lte: "emails.lte",
    emails_type_code_some: "emails.type.code.some",
    expand: "expand",
    incorporation_date_gte: "incorporationDate.gte",
    incorporation_date_lte: "incorporationDate.lte",
    legal_name_in: "legalName.in",
    legal_name_nin: "legalName.nin",
    limit: "limit",
    lists_none: "lists.none",
    lists_some: "lists.some",
    max_age: "maxAge",
    municipality_in: "municipality.in",
    names_none: "names.none",
    names_some: "names.some",
    order: "order",
    participations_gte: "participations.gte",
    participations_lte: "participations.lte",
    phones_area_none: "phones.area.none",
    phones_area_some: "phones.area.some",
    phones_gte: "phones.gte",
    phones_lte: "phones.lte",
    phones_number_none: "phones.number.none",
    phones_number_some: "phones.number.some",
    phones_type_code_some: "phones.type.code.some",
    primary_activity_code_in: "primaryActivity.code.in",
    primary_activity_code_nin: "primaryActivity.code.nin",
    search: "search",
    secondary_activities_code_none: "secondaryActivities.code.none",
    secondary_activities_code_some: "secondaryActivities.code.some",
    sort: "sort",
    special_status_code_in: "specialStatus.code.in",
    special_status_date_gte: "specialStatusDate.gte",
    special_status_date_lte: "specialStatusDate.lte",
    state_in: "state.in",
    state_registry_max_age: "stateRegistry.maxAge",
    state_registry_states: "stateRegistry.states",
    state_registry_view: "stateRegistry.view",
    status_code_in: "status.code.in",
    status_date_gte: "statusDate.gte",
    status_date_lte: "statusDate.lte",
    status_reason_code_in: "statusReason.code.in",
    suframa_max_age: "suframa.maxAge",
    tax_id_in: "taxId.in",
    trade_name_none: "tradeName.none",
    trade_name_some: "tradeName.some",
    type: "type",
    type_code_in: "type.code.in"
  }

  @list_body_keys %{
    name: "name",
    type: "type",
    items: "items",
    operation: "operation"
  }

  @type result(t) :: {:ok, t} | {:error, Cnpja.Error.t()}

  # -- Establishments ---------------------------------------------------------

  @doc """
  Fetches an establishment by CNPJ (`GET /v2/establishments/{taxId}`).

  A `206` (partial) response is returned as `{:ok, establishment}`.

  ## Options

    * `:expand` - list of `"address.coordinates"`, `"company.taxRegime"`, `"stateRegistry"`,
      `"suframa"`.
    * `:max_age` - cache age (integer days or string such as `"45d"`).
    * `:company_tax_regime_view` - `"SUMMARY"` (default) or `"DETAILED"`.
    * `:company_tax_regime_max_age`
    * `:state_registry_states` - list of `"ORIGIN"` (default), `"ALL"` or UF codes.
    * `:state_registry_view` - `"SUMMARY"` (default) or `"DETAILED"`.
    * `:state_registry_max_age`, `:suframa_max_age`
    * SDK options: `:api_key`, `:base_url`, `:receive_timeout`, `:accept_language`.
  """
  @spec get_establishment(String.t(), keyword()) :: result(Establishment.t())
  def get_establishment(tax_id, opts \\ []) do
    with {:ok, body} <- do_get("/v2/establishments/#{seg(tax_id)}", opts) do
      {:ok, Establishment.from_map(body)}
    end
  end

  @doc """
  Searches establishments (`GET /v2/establishments`), returning a `Cnpja.V2.Page`.

  Use `page.next_cursor` as `:cursor` to fetch the next page.

  ## Options

    * `:cursor`, `:limit` (1..1000, default 10), `:search`
    * `:sort` - `"relevance"`, `"taxId"`, `"incorporationDate"`, `"company.shareCapital"`,
      `"company.legalName"`
    * `:order` - `"ASC"` or `"DESC"`
    * `:lists_some` / `:lists_none` - list ids (UUIDs)
    * `:status_code_in` - `"ACTIVE"`, `"CLOSED"`, `"NONCOMPLIANT"`, `"SUSPENDED"`, `"VOID"`
    * `:type_code_in` - `"HEAD"`, `"BRANCH"`
    * `:company_size_code_in` - `"MICRO"`, `"SMALL"`, `"OTHER"`
    * `:phones_type_code_some` / `:emails_type_code_some` - e.g. `"LANDLINE"`, `"MOBILE"`
    * Filters by name (`names_some`, `names_none`, `trade_name_some`, `company_legal_name_some`),
      dates (`incorporation_date_gte`, `status_date_lte`, ...), address
      (`address_state_in`, `address_postal_code_in`, `address_municipality_in`, ...),
      phones/emails (`phones_gte`, `emails_domain_some`, ...), activities
      (`primary_activity_code_in`, `economic_activities_code_some`, ...), company
      (`company_id_in`, `company_share_capital_gte`, `company_legal_nature_code_in`,
      `company_tax_regime_type_code_in`, ...). Every filter in the OpenAPI spec is available
      with the naming rule described in `Cnpja.V2`.
    * SDK options: `:api_key`, `:base_url`, `:receive_timeout`, `:accept_language`.
  """
  @spec search_establishments(keyword()) :: result(Page.t(Establishment.t()))
  def search_establishments(opts \\ []) do
    with {:ok, body} <- do_get("/v2/establishments", opts) do
      {:ok, Page.from_map(body, &Establishment.from_map/1)}
    end
  end

  @doc """
  Downloads the establishment dossier as a PDF binary
  (`GET /v2/establishments/{taxId}/dossier`).

  A `206` response is returned as `{:ok, binary}`.

  ## Options

    * `:certificates` - list of `"RFB_REGISTRATION"`, `"RFB_PARTNERS"`,
      `"SIMPLES_NACIONAL_OPTION"`, `"CCC_REGISTRATIONS"`, `"SUFRAMA_REGISTRATION"`.
    * `:max_age`
    * SDK options.
  """
  @spec get_establishment_dossier(String.t(), keyword()) :: result(binary())
  def get_establishment_dossier(tax_id, opts \\ []) do
    do_get_binary("/v2/establishments/#{seg(tax_id)}/dossier", opts)
  end

  @doc """
  Downloads the establishment map image (`GET /v2/establishments/{taxId}/map`).

  ## Options

    * `:type` - `"ROADMAP"` (default), `"TERRAIN"`, `"SATELLITE"`, `"HYBRID"`.
    * SDK options.
  """
  @spec get_establishment_map(String.t(), keyword()) :: result(binary())
  def get_establishment_map(tax_id, opts \\ []) do
    do_get_binary("/v2/establishments/#{seg(tax_id)}/map", opts)
  end

  @doc """
  Downloads the establishment Street View image
  (`GET /v2/establishments/{taxId}/street-view`).

  ## Options

    * SDK options only (`:api_key`, `:base_url`, `:receive_timeout`, `:accept_language`).
  """
  @spec get_establishment_street_view(String.t(), keyword()) :: result(binary())
  def get_establishment_street_view(tax_id, opts \\ []) do
    do_get_binary("/v2/establishments/#{seg(tax_id)}/street-view", opts)
  end

  # -- Individuals ------------------------------------------------------------

  @doc """
  Fetches an individual by CPF (`GET /v2/individuals/{taxId}`).

  A `206` response is returned as `{:ok, individual}`.

  ## Options

    * `:expand` - list of `"stateRegistry"`, `"suframa"`.
    * `:max_age`
    * `:state_registry_states` - list of `"ALL"` or UF codes.
    * `:state_registry_view` - `"SUMMARY"` (default) or `"DETAILED"`.
    * `:state_registry_max_age`, `:suframa_max_age`
    * SDK options.
  """
  @spec get_individual(String.t(), keyword()) :: result(Individual.t())
  def get_individual(tax_id, opts \\ []) do
    with {:ok, body} <- do_get("/v2/individuals/#{seg(tax_id)}", opts) do
      {:ok, Individual.from_map(body)}
    end
  end

  @doc """
  Downloads the individual dossier as a PDF binary
  (`GET /v2/individuals/{taxId}/dossier`).

  ## Options

    * `:certificates` - same values as `get_establishment_dossier/2`.
    * `:max_age`
    * SDK options.
  """
  @spec get_individual_dossier(String.t(), keyword()) :: result(binary())
  def get_individual_dossier(tax_id, opts \\ []) do
    do_get_binary("/v2/individuals/#{seg(tax_id)}/dossier", opts)
  end

  # -- Companies and people ---------------------------------------------------

  @doc """
  Fetches a company by its 8-character id (CNPJ root) (`GET /v2/companies/{id}`).

  ## Options

    * SDK options only.
  """
  @spec get_company(String.t(), keyword()) :: result(Company.t())
  def get_company(id, opts \\ []) do
    with {:ok, body} <- do_get("/v2/companies/#{seg(id)}", opts) do
      {:ok, Company.from_map(body)}
    end
  end

  @doc """
  Fetches a person by UUID (`GET /v2/people/{id}`).

  ## Options

    * SDK options only.
  """
  @spec get_person(String.t(), keyword()) :: result(Person.t())
  def get_person(id, opts \\ []) do
    with {:ok, body} <- do_get("/v2/people/#{seg(id)}", opts) do
      {:ok, Person.from_map(body)}
    end
  end

  @doc """
  Searches people (`GET /v2/people`), returning a `Cnpja.V2.Page`.

  ## Options

    * `:cursor`, `:limit`, `:search`
    * `:sort` - `"relevance"`, `"legalName"`, `"participations"`
    * `:order` - `"ASC"` or `"DESC"`
    * `:type_code_in` - `"ESTABLISHMENT"`, `"FOREIGNER"`, `"INDIVIDUAL"`, `"UNKNOWN"`
    * `:legal_name_in`, `:legal_name_nin`, `:tax_id_in`
    * `:age_group_in` - `"0-12"`, `"13-20"`, `"21-30"`, `"31-40"`, `"41-50"`, `"51-60"`,
      `"61-70"`, `"71-80"`, `"81+"`
    * `:domicile_country_code_in`, `:domicile_country_code_nin`
    * `:participations_gte`, `:participations_lte`
    * SDK options.
  """
  @spec search_people(keyword()) :: result(Page.t(Person.t()))
  def search_people(opts \\ []) do
    with {:ok, body} <- do_get("/v2/people", opts) do
      {:ok, Page.from_map(body, &Person.from_map/1)}
    end
  end

  # -- Postal codes -----------------------------------------------------------

  @doc """
  Fetches a postal code (CEP, 8 digits) (`GET /v2/postal-codes/{code}`).

  ## Options

    * SDK options only.
  """
  @spec get_postal_code(String.t(), keyword()) :: result(PostalCode.t())
  def get_postal_code(code, opts \\ []) do
    with {:ok, body} <- do_get("/v2/postal-codes/#{seg(code)}", opts) do
      {:ok, PostalCode.from_map(body)}
    end
  end

  @doc """
  Searches postal codes (`GET /v2/postal-codes`), returning a `Cnpja.V2.Page`.

  ## Options

    * `:cursor`, `:limit`, `:search`
    * `:sort` - `"relevance"`, `"code"`, `"state"`, `"city"`, `"municipality"`
    * `:order` - `"ASC"` or `"DESC"`
    * `:status_code_in` - `"ACTIVE"`, `"DEACTIVATED"`
    * `:type_code_in` - `"COMMUNITY_PO_BOX"`, `"LARGE_RECIPIENT"`, `"LOCALITY"`,
      `"OPERATIONAL_UNIT"`, `"STREET"`
    * `:state_in` - UF codes; `:municipality_in` - 7-digit IBGE codes
    * SDK options.
  """
  @spec search_postal_codes(keyword()) :: result(Page.t(PostalCode.t()))
  def search_postal_codes(opts \\ []) do
    with {:ok, body} <- do_get("/v2/postal-codes", opts) do
      {:ok, Page.from_map(body, &PostalCode.from_map/1)}
    end
  end

  # -- Lists ------------------------------------------------------------------

  @doc """
  Creates a list (`POST /v2/lists`, answers `201` with the created list).

  `attrs` is a keyword list or a map with atom keys (snake_case):

    * `:name` (required) - list name
    * `:type` - defaults to `"ESTABLISHMENT"` (the only type supported)
    * `:items` - list of CNPJs

  SDK options (`:api_key`, `:base_url`, ...) may be mixed into `attrs`. Unknown keys raise
  `ArgumentError`.

  ## Example

      {:ok, list} = Cnpja.V2.create_list(name: "Clients", items: ["37335118000180"])
  """
  @spec create_list(keyword() | map(), keyword()) :: result(CnpjList.t())
  def create_list(attrs, opts \\ []) do
    {attrs, opts} = split_attrs_opts(attrs, opts)
    body = attrs |> build_list_body() |> Map.put_new("type", "ESTABLISHMENT")

    with {:ok, body} <- Client.post("/v2/lists", body, sdk_opts(opts)) do
      {:ok, CnpjList.from_map(body)}
    end
  end

  @doc """
  Searches lists (`GET /v2/lists`), returning a `Cnpja.V2.Page`.

  ## Options

    * `:cursor`, `:limit`, `:search`
    * `:sort` - `"createdAt"` (default), `"updatedAt"`, `"name"`, `"size"`
    * `:order` - `"ASC"` or `"DESC"`
    * SDK options.
  """
  @spec search_lists(keyword()) :: result(Page.t(CnpjList.t()))
  def search_lists(opts \\ []) do
    with {:ok, body} <- do_get("/v2/lists", opts) do
      {:ok, Page.from_map(body, &CnpjList.from_map/1)}
    end
  end

  @doc """
  Fetches a list by id (`GET /v2/lists/{listId}`).

  ## Options

    * SDK options only.
  """
  @spec get_list(String.t(), keyword()) :: result(CnpjList.t())
  def get_list(id, opts \\ []) do
    with {:ok, body} <- do_get("/v2/lists/#{seg(id)}", opts) do
      {:ok, CnpjList.from_map(body)}
    end
  end

  @doc """
  Updates a list (`PATCH /v2/lists/{listId}`, answers `200` with the updated list).

  `attrs` is a keyword list or a map with atom keys:

    * `:name` - new name
    * `:items` - list of CNPJs (requires `:operation`)
    * `:operation` - `"ADD"`, `"REMOVE"` or `"REPLACE"` (requires `:items`)

  SDK options may be mixed into `attrs`.

  ## Example

      {:ok, list} = Cnpja.V2.update_list(id, items: ["07526557000100"], operation: "ADD")
  """
  @spec update_list(String.t(), keyword() | map(), keyword()) :: result(CnpjList.t())
  def update_list(id, attrs, opts \\ []) do
    {attrs, opts} = split_attrs_opts(attrs, opts)

    with {:ok, body} <-
           Client.patch("/v2/lists/#{seg(id)}", build_list_body(attrs), sdk_opts(opts)) do
      {:ok, CnpjList.from_map(body)}
    end
  end

  @doc """
  Deletes a list (`DELETE /v2/lists/{listId}`, answers `204`). Returns `:ok`.

  ## Options

    * SDK options only.
  """
  @spec delete_list(String.t(), keyword()) :: :ok | {:error, Cnpja.Error.t()}
  def delete_list(id, opts \\ []) do
    Client.delete("/v2/lists/#{seg(id)}", sdk_opts(opts))
  end

  # -- Internals --------------------------------------------------------------

  defp do_get(path, opts) do
    Client.get(path, build_query(opts), sdk_opts(opts))
  end

  defp do_get_binary(path, opts) do
    Client.get_binary(path, build_query(opts), sdk_opts(opts))
  end

  defp seg(value), do: value |> to_string() |> URI.encode(&URI.char_unreserved?/1)

  defp sdk_opts(opts), do: Keyword.take(opts, @sdk_keys)

  defp split_attrs_opts(attrs, opts) when is_list(attrs) do
    sdk = Keyword.take(attrs, @sdk_keys)
    {attrs |> Keyword.drop(@sdk_keys) |> Map.new(), Keyword.merge(sdk, opts)}
  end

  defp split_attrs_opts(attrs, opts) when is_map(attrs) do
    {sdk, rest} = Map.split(attrs, @sdk_keys)
    {rest, Keyword.merge(Map.to_list(sdk), opts)}
  end

  defp build_list_body(attrs) do
    Map.new(attrs, fn
      {key, value} when is_atom(key) ->
        case Map.fetch(@list_body_keys, key) do
          {:ok, name} -> {name, to_body_value(value)}
          :error -> raise ArgumentError, unknown_list_key_message(key)
        end

      {key, value} when is_binary(key) ->
        {key, to_body_value(value)}
    end)
  end

  defp unknown_list_key_message(key) do
    "unknown list attribute #{inspect(key)}; expected one of " <>
      inspect(Map.keys(@list_body_keys)) <> " (or a string key to send it literally)"
  end

  defp to_body_value(value) when is_atom(value) and not is_nil(value) and not is_boolean(value),
    do: Atom.to_string(value)

  defp to_body_value(value) when is_list(value), do: Enum.map(value, &to_body_value/1)
  defp to_body_value(value), do: value

  defp build_query(opts) do
    opts
    |> Enum.reject(fn {key, _} -> key in @sdk_keys end)
    |> Enum.map(fn {key, value} -> {query_name(key), query_value(key, value)} end)
  end

  defp query_name(key) when is_binary(key), do: key

  defp query_name(key) when is_atom(key) do
    case Map.fetch(@param_map, key) do
      {:ok, name} ->
        name

      :error ->
        raise ArgumentError,
              "unknown Cnpja.V2 option #{inspect(key)}. The v2 API rejects unknown query " <>
                "parameters; use a string key (e.g. \"some.param\") to send it literally"
    end
  end

  defp query_value(key, value) when is_atom(key) do
    if max_age_key?(key), do: max_age_value(value), else: normalize_value(value)
  end

  defp query_value(_key, value), do: normalize_value(value)

  defp max_age_key?(:max_age), do: true
  defp max_age_key?(key), do: key |> Atom.to_string() |> String.ends_with?("_max_age")

  defp max_age_value(days) when is_integer(days), do: "#{days}d"
  defp max_age_value(value), do: normalize_value(value)

  defp normalize_value(value) when is_list(value), do: Enum.map(value, &normalize_value/1)

  defp normalize_value(value) when is_atom(value) and not is_nil(value) and not is_boolean(value),
    do: Atom.to_string(value)

  defp normalize_value(value), do: value
end
