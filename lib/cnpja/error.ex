defmodule Cnpja.Error do
  @moduledoc """
  Error returned by the CNPJá API (v1 and v2).

  ## Fields

    * `:status` - HTTP status (`0` for transport errors, with the exception text in `:message`).
    * `:code` - API error code. An integer in v1, a string in v2. Always branch on `code`
      (and `status`), never on `message`, which is human-readable text and may change or be
      localized via `Accept-Language`.
    * `:message` - human-readable description.
    * `:trace_id` - (v2) request trace id (`"traceId"`); include it when contacting support.
    * `:errors` - (v2, HTTP 400) list of per-field validation errors, as maps with atom keys
      `%{field: String.t(), code: String.t(), message: String.t()}`; `nil` when the response
      has none.
    * `:constraints` - (v1, HTTP 400) violated constraints.
    * `:required` / `:remaining` - (v1, HTTP 429) credits required and remaining.
    * `:raw` - the decoded response body, exactly as received.

  ## v2 error codes

  Examples of v2 codes: `"API_KEY_INVALID"` (401), `"PAGE_CURSOR_INVALID"` (400) and
  `"ESTABLISHMENT_NOT_FOUND"` (404). 402 and 429 also carry string codes.

      case Cnpja.V2.get_establishment("37335118000180") do
        {:ok, establishment} ->
          establishment

        {:error, %Cnpja.Error{code: "ESTABLISHMENT_NOT_FOUND"}} ->
          :not_found

        {:error, %Cnpja.Error{status: 400, errors: errors}} ->
          {:invalid, errors}

        {:error, %Cnpja.Error{code: "API_KEY_INVALID", trace_id: trace_id}} ->
          {:bad_key, trace_id}

        {:error, %Cnpja.Error{} = error} ->
          {:error, error}
      end
  """

  defstruct [
    :status,
    :code,
    :message,
    :constraints,
    :required,
    :remaining,
    :trace_id,
    :errors,
    :raw
  ]

  @type validation_error :: %{
          field: String.t() | nil,
          code: String.t() | nil,
          message: String.t() | nil
        }

  @type t :: %__MODULE__{
          status: integer(),
          code: integer() | String.t() | nil,
          message: String.t(),
          constraints: [String.t()] | nil,
          required: integer() | nil,
          remaining: integer() | nil,
          trace_id: String.t() | nil,
          errors: [validation_error()] | nil,
          raw: map()
        }

  @doc false
  @spec from_response(integer(), map()) :: t()
  def from_response(400, body) do
    %__MODULE__{
      status: 400,
      code: body["code"],
      message: body["message"] || "Validation error",
      constraints: body["constraints"] || [],
      trace_id: body["traceId"],
      errors: parse_errors(body["errors"]),
      raw: body
    }
  end

  def from_response(429, body) do
    %__MODULE__{
      status: 429,
      code: body["code"],
      message: body["message"] || "Rate limit exceeded",
      required: body["required"],
      remaining: body["remaining"],
      trace_id: body["traceId"],
      raw: body
    }
  end

  def from_response(status, body) do
    %__MODULE__{
      status: status,
      code: body["code"],
      message: body["message"] || "HTTP #{status}",
      trace_id: body["traceId"],
      raw: body
    }
  end

  defp parse_errors(errors) when is_list(errors) do
    Enum.map(errors, fn
      %{} = e -> %{field: e["field"], code: e["code"], message: e["message"]}
      other -> %{field: nil, code: nil, message: to_string(other)}
    end)
  end

  defp parse_errors(_), do: nil
end
