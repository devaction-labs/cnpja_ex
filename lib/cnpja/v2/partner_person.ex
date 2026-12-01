defmodule Cnpja.V2.PartnerPerson do
  @moduledoc "Person of a partner or legal representative."

  alias Cnpja.V2.Code

  defstruct [:id, :type, :legal_name, :tax_id, :domicile_country, :age_group]

  @type t :: %__MODULE__{
          id: String.t(),
          type: Code.t() | nil,
          legal_name: String.t(),
          tax_id: String.t() | nil,
          domicile_country: Code.t() | nil,
          age_group: String.t() | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      id: map["id"],
      type: Code.from_map_nullable(map["type"]),
      legal_name: map["legalName"],
      tax_id: map["taxId"],
      domicile_country: Code.from_map_nullable(map["domicileCountry"]),
      age_group: map["ageGroup"]
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
