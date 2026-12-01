defmodule Cnpja.V2.Establishment do
  @moduledoc "Establishment identified by a full CNPJ. `state_registry` and `suframa` are nil unless requested."

  alias Cnpja.V2.Address
  alias Cnpja.V2.Code
  alias Cnpja.V2.Email
  alias Cnpja.V2.EstablishmentCompany
  alias Cnpja.V2.Phone
  alias Cnpja.V2.StateRegistry
  alias Cnpja.V2.Suframa

  @enforce_keys [:tax_id]
  defstruct [
    :updated_at,
    :tax_id,
    :incorporation_date,
    :company,
    :type,
    :trade_name,
    :status_date,
    :status,
    :status_reason,
    :special_status_date,
    :special_status,
    :address,
    :phones,
    :emails,
    :primary_activity,
    :secondary_activities,
    :state_registry,
    :suframa
  ]

  @type t :: %__MODULE__{
          updated_at: String.t(),
          tax_id: String.t(),
          incorporation_date: String.t(),
          company: EstablishmentCompany.t() | nil,
          type: Code.t() | nil,
          trade_name: String.t() | nil,
          status_date: String.t(),
          status: Code.t() | nil,
          status_reason: Code.t() | nil,
          special_status_date: String.t() | nil,
          special_status: Code.t() | nil,
          address: Address.t() | nil,
          phones: [Phone.t()],
          emails: [Email.t()],
          primary_activity: Code.t() | nil,
          secondary_activities: [Code.t()],
          state_registry: StateRegistry.t() | nil,
          suframa: Suframa.t() | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      updated_at: map["updatedAt"],
      tax_id: map["taxId"],
      incorporation_date: map["incorporationDate"],
      company: EstablishmentCompany.from_map_nullable(map["company"]),
      type: Code.from_map_nullable(map["type"]),
      trade_name: map["tradeName"],
      status_date: map["statusDate"],
      status: Code.from_map_nullable(map["status"]),
      status_reason: Code.from_map_nullable(map["statusReason"]),
      special_status_date: map["specialStatusDate"],
      special_status: Code.from_map_nullable(map["specialStatus"]),
      address: Address.from_map_nullable(map["address"]),
      phones: Enum.map(map["phones"] || [], &Phone.from_map/1),
      emails: Enum.map(map["emails"] || [], &Email.from_map/1),
      primary_activity: Code.from_map_nullable(map["primaryActivity"]),
      secondary_activities: Enum.map(map["secondaryActivities"] || [], &Code.from_map/1),
      state_registry: StateRegistry.from_map_nullable(map["stateRegistry"]),
      suframa: Suframa.from_map_nullable(map["suframa"])
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
