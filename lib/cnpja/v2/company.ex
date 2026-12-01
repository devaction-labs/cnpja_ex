defmodule Cnpja.V2.Company do
  @moduledoc "Company (root CNPJ)."

  alias Cnpja.V2.Code
  alias Cnpja.V2.EstablishmentRef
  alias Cnpja.V2.Partner
  alias Cnpja.V2.TaxRegime

  @enforce_keys [:id]
  defstruct [
    :updated_at,
    :id,
    :legal_name,
    :share_capital,
    :legal_nature,
    :size,
    :federative_entity,
    :tax_regime,
    :partners,
    :establishments
  ]

  @type t :: %__MODULE__{
          updated_at: String.t(),
          id: String.t(),
          legal_name: String.t(),
          share_capital: number(),
          legal_nature: Code.t() | nil,
          size: Code.t() | nil,
          federative_entity: Code.t() | nil,
          tax_regime: TaxRegime.t() | nil,
          partners: [Partner.t()],
          establishments: [EstablishmentRef.t()]
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      updated_at: map["updatedAt"],
      id: map["id"],
      legal_name: map["legalName"],
      share_capital: map["shareCapital"],
      legal_nature: Code.from_map_nullable(map["legalNature"]),
      size: Code.from_map_nullable(map["size"]),
      federative_entity: Code.from_map_nullable(map["federativeEntity"]),
      tax_regime: TaxRegime.from_map_nullable(map["taxRegime"]),
      partners: Enum.map(map["partners"] || [], &Partner.from_map/1),
      establishments: Enum.map(map["establishments"] || [], &EstablishmentRef.from_map/1)
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
