defmodule Cnpja.V2.EstablishmentCompany do
  @moduledoc "Company of an establishment (also used in establishment pages)."

  alias Cnpja.V2.Code
  alias Cnpja.V2.Partner
  alias Cnpja.V2.TaxRegime

  @enforce_keys [:id]
  defstruct [
    :id,
    :legal_name,
    :share_capital,
    :legal_nature,
    :size,
    :federative_entity,
    :tax_regime,
    :partners
  ]

  @type t :: %__MODULE__{
          id: String.t(),
          legal_name: String.t(),
          share_capital: number(),
          legal_nature: Code.t() | nil,
          size: Code.t() | nil,
          federative_entity: Code.t() | nil,
          tax_regime: TaxRegime.t() | nil,
          partners: [Partner.t()]
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      id: map["id"],
      legal_name: map["legalName"],
      share_capital: map["shareCapital"],
      legal_nature: Code.from_map_nullable(map["legalNature"]),
      size: Code.from_map_nullable(map["size"]),
      federative_entity: Code.from_map_nullable(map["federativeEntity"]),
      tax_regime: TaxRegime.from_map_nullable(map["taxRegime"]),
      partners: Enum.map(map["partners"] || [], &Partner.from_map/1)
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
