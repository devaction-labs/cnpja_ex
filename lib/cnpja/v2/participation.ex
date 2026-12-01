defmodule Cnpja.V2.Participation do
  @moduledoc "Participation of a person in a company."

  alias Cnpja.V2.Code
  alias Cnpja.V2.LegalRepresentative
  alias Cnpja.V2.ParticipationCompany

  defstruct [:role, :admission_date, :legal_representative, :company]

  @type t :: %__MODULE__{
          role: Code.t() | nil,
          admission_date: String.t() | nil,
          legal_representative: LegalRepresentative.t() | nil,
          company: ParticipationCompany.t() | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      role: Code.from_map_nullable(map["role"]),
      admission_date: map["admissionDate"],
      legal_representative: LegalRepresentative.from_map_nullable(map["legalRepresentative"]),
      company: ParticipationCompany.from_map_nullable(map["company"])
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
