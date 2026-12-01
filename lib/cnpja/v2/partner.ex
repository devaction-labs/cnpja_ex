defmodule Cnpja.V2.Partner do
  @moduledoc "Partner of a company."

  alias Cnpja.V2.Code
  alias Cnpja.V2.LegalRepresentative
  alias Cnpja.V2.PartnerPerson

  defstruct [:role, :admission_date, :legal_representative, :person]

  @type t :: %__MODULE__{
          role: Code.t() | nil,
          admission_date: String.t() | nil,
          legal_representative: LegalRepresentative.t() | nil,
          person: PartnerPerson.t() | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      role: Code.from_map_nullable(map["role"]),
      admission_date: map["admissionDate"],
      legal_representative: LegalRepresentative.from_map_nullable(map["legalRepresentative"]),
      person: PartnerPerson.from_map_nullable(map["person"])
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
