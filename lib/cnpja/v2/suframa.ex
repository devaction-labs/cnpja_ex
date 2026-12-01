defmodule Cnpja.V2.Suframa do
  @moduledoc "Suframa registry."

  alias Cnpja.V2.SuframaRegistration

  defstruct [:updated_at, :registrations]

  @type t :: %__MODULE__{
          updated_at: String.t(),
          registrations: [SuframaRegistration.t()]
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      updated_at: map["updatedAt"],
      registrations: Enum.map(map["registrations"] || [], &SuframaRegistration.from_map/1)
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
