defmodule Cnpja.V2.Code do
  @moduledoc "Code {code, label} DTO shared by every v2 resource that exposes a code with a label."

  @enforce_keys [:code, :label]
  defstruct [:code, :label]

  @type t :: %__MODULE__{
          code: String.t(),
          label: String.t()
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      code: map["code"],
      label: map["label"]
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
