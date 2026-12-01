defmodule Cnpja.V2.Person do
  @moduledoc "Person registry with its company participations."

  alias Cnpja.V2.Code
  alias Cnpja.V2.Participation

  @enforce_keys [:id]
  defstruct [
    :updated_at,
    :id,
    :type,
    :legal_name,
    :tax_id,
    :domicile_country,
    :age_group,
    :participations
  ]

  @type t :: %__MODULE__{
          updated_at: String.t(),
          id: String.t(),
          type: Code.t() | nil,
          legal_name: String.t(),
          tax_id: String.t() | nil,
          domicile_country: Code.t() | nil,
          age_group: String.t() | nil,
          participations: [Participation.t()]
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      updated_at: map["updatedAt"],
      id: map["id"],
      type: Code.from_map_nullable(map["type"]),
      legal_name: map["legalName"],
      tax_id: map["taxId"],
      domicile_country: Code.from_map_nullable(map["domicileCountry"]),
      age_group: map["ageGroup"],
      participations: Enum.map(map["participations"] || [], &Participation.from_map/1)
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
