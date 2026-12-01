defmodule Cnpja.V2.StateRegistry do
  @moduledoc "State registry (registrations and tax restrictions)."

  alias Cnpja.V2.StateRegistration
  alias Cnpja.V2.TaxRestriction

  defstruct [:updated_at, :registrations, :tax_restrictions]

  @type t :: %__MODULE__{
          updated_at: String.t(),
          registrations: [StateRegistration.t()],
          tax_restrictions: [TaxRestriction.t()]
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      updated_at: map["updatedAt"],
      registrations: Enum.map(map["registrations"] || [], &StateRegistration.from_map/1),
      tax_restrictions: Enum.map(map["taxRestrictions"] || [], &TaxRestriction.from_map/1)
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
