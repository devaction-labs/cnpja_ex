defmodule Cnpja.V2.StateRegistration do
  @moduledoc "State registration."

  alias Cnpja.V2.Address
  alias Cnpja.V2.Code

  @enforce_keys [:number]
  defstruct [
    :updated_at,
    :number,
    :state,
    :type,
    :status_date,
    :is_enabled,
    :has_restriction,
    :activity_start_date,
    :activity_end_date,
    :has_exceeded_sublimit,
    :address,
    :primary_activity,
    :authorized_tax_documents
  ]

  @type t :: %__MODULE__{
          updated_at: String.t(),
          number: String.t(),
          state: String.t(),
          type: Code.t() | nil,
          status_date: String.t(),
          is_enabled: boolean(),
          has_restriction: boolean(),
          activity_start_date: String.t() | nil,
          activity_end_date: String.t() | nil,
          has_exceeded_sublimit: boolean() | nil,
          address: Address.t() | nil,
          primary_activity: Code.t() | nil,
          authorized_tax_documents: [Code.t()] | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      updated_at: map["updatedAt"],
      number: map["number"],
      state: map["state"],
      type: Code.from_map_nullable(map["type"]),
      status_date: map["statusDate"],
      is_enabled: map["isEnabled"],
      has_restriction: map["hasRestriction"],
      activity_start_date: map["activityStartDate"],
      activity_end_date: map["activityEndDate"],
      has_exceeded_sublimit: map["hasExceededSublimit"],
      address: Address.from_map_nullable(map["address"]),
      primary_activity: Code.from_map_nullable(map["primaryActivity"]),
      authorized_tax_documents: map_list(map["authorizedTaxDocuments"], &Code.from_map/1)
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)

  defp map_list(nil, _fun), do: nil
  defp map_list(list, fun) when is_list(list), do: Enum.map(list, fun)
end
