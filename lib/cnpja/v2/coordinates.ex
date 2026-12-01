defmodule Cnpja.V2.Coordinates do
  @moduledoc "Geographic coordinates of an establishment address."

  defstruct [:latitude, :longitude, :precision]

  @type t :: %__MODULE__{
          latitude: float() | nil,
          longitude: float() | nil,
          precision: String.t() | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      latitude: map["latitude"],
      longitude: map["longitude"],
      precision: map["precision"]
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
