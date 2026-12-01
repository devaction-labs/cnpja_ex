defmodule Cnpja.V2.LegalRepresentative do
  @moduledoc "Legal representative of a partner."

  alias Cnpja.V2.Code
  alias Cnpja.V2.PartnerPerson

  defstruct [:person, :role]

  @type t :: %__MODULE__{
          person: PartnerPerson.t() | nil,
          role: Code.t() | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      person: PartnerPerson.from_map_nullable(map["person"]),
      role: Code.from_map_nullable(map["role"])
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
