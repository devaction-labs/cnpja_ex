defmodule Cnpja.V2.EstablishmentRef do
  @moduledoc "Establishment summary listed under a company."

  alias Cnpja.V2.Address
  alias Cnpja.V2.Code

  @enforce_keys [:updated_at, :tax_id]
  defstruct [
    :updated_at,
    :id,
    :tax_id,
    :incorporation_date,
    :type,
    :trade_name,
    :status_date,
    :status,
    :status_reason,
    :special_status_date,
    :special_status,
    :address,
    :primary_activity
  ]

  @type t :: %__MODULE__{
          updated_at: String.t(),
          id: String.t(),
          tax_id: String.t(),
          incorporation_date: String.t(),
          type: Code.t() | nil,
          trade_name: String.t() | nil,
          status_date: String.t(),
          status: Code.t() | nil,
          status_reason: Code.t() | nil,
          special_status_date: String.t() | nil,
          special_status: Code.t() | nil,
          address: Address.t() | nil,
          primary_activity: Code.t() | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      updated_at: map["updatedAt"],
      id: map["id"],
      tax_id: map["taxId"],
      incorporation_date: map["incorporationDate"],
      type: Code.from_map_nullable(map["type"]),
      trade_name: map["tradeName"],
      status_date: map["statusDate"],
      status: Code.from_map_nullable(map["status"]),
      status_reason: Code.from_map_nullable(map["statusReason"]),
      special_status_date: map["specialStatusDate"],
      special_status: Code.from_map_nullable(map["specialStatus"]),
      address: Address.from_map_nullable(map["address"]),
      primary_activity: Code.from_map_nullable(map["primaryActivity"])
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
