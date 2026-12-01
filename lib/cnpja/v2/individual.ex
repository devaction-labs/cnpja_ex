defmodule Cnpja.V2.Individual do
  @moduledoc "Individual (CPF) registry."

  alias Cnpja.V2.StateRegistry
  alias Cnpja.V2.Suframa

  @enforce_keys [:tax_id]
  defstruct [:updated_at, :tax_id, :legal_name, :state_registry, :suframa]

  @type t :: %__MODULE__{
          updated_at: String.t(),
          tax_id: String.t(),
          legal_name: String.t(),
          state_registry: StateRegistry.t() | nil,
          suframa: Suframa.t() | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      updated_at: map["updatedAt"],
      tax_id: map["taxId"],
      legal_name: map["legalName"],
      state_registry: StateRegistry.from_map_nullable(map["stateRegistry"]),
      suframa: Suframa.from_map_nullable(map["suframa"])
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
