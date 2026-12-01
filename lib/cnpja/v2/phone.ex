defmodule Cnpja.V2.Phone do
  @moduledoc "Phone of an establishment."

  alias Cnpja.V2.Code

  @enforce_keys [:number]
  defstruct [:number, :type]

  @type t :: %__MODULE__{
          number: String.t(),
          type: Code.t() | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      number: map["number"],
      type: Code.from_map_nullable(map["type"])
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
