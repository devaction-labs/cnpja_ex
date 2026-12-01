defmodule Cnpja.V2.ParticipationCompany do
  @moduledoc "Company of a person participation."

  alias Cnpja.V2.Code

  @enforce_keys [:id]
  defstruct [
    :updated_at,
    :id,
    :legal_name,
    :share_capital,
    :legal_nature,
    :size,
    :federative_entity
  ]

  @type t :: %__MODULE__{
          updated_at: String.t(),
          id: String.t(),
          legal_name: String.t(),
          share_capital: number(),
          legal_nature: Code.t() | nil,
          size: Code.t() | nil,
          federative_entity: Code.t() | nil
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
      federative_entity: Code.from_map_nullable(map["federativeEntity"])
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
