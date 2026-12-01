defmodule Cnpja.V2.TaxRestriction do
  @moduledoc "State registration tax restriction. `issuer` and `recipient` are UF codes."

  @enforce_keys [:issuer, :recipient]
  defstruct [:issuer, :recipient]

  @type t :: %__MODULE__{
          issuer: String.t(),
          recipient: String.t()
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      issuer: map["issuer"],
      recipient: map["recipient"]
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
