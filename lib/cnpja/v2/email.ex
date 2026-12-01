defmodule Cnpja.V2.Email do
  @moduledoc "Email of an establishment."

  alias Cnpja.V2.Code

  @enforce_keys [:address]
  defstruct [:address, :type]

  @type t :: %__MODULE__{
          address: String.t(),
          type: Code.t() | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      address: map["address"],
      type: Code.from_map_nullable(map["type"])
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
