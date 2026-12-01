defmodule Cnpja.V2.List do
  @moduledoc "List of CNPJs or CPFs."

  @enforce_keys [:id]
  defstruct [:id, :type, :name, :size, :created_at, :updated_at]

  @type t :: %__MODULE__{
          id: String.t(),
          type: String.t(),
          name: String.t(),
          size: integer(),
          created_at: String.t(),
          updated_at: String.t()
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      id: map["id"],
      type: map["type"],
      name: map["name"],
      size: map["size"],
      created_at: map["createdAt"],
      updated_at: map["updatedAt"]
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
