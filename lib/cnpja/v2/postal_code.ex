defmodule Cnpja.V2.PostalCode do
  @moduledoc "Postal code (CEP) registry."

  alias Cnpja.V2.Code

  @enforce_keys [:code]
  defstruct [
    :updated_at,
    :code,
    :type,
    :status,
    :name,
    :street,
    :number,
    :details,
    :district,
    :city,
    :state,
    :municipality
  ]

  @type t :: %__MODULE__{
          updated_at: String.t(),
          code: String.t(),
          type: Code.t() | nil,
          status: Code.t() | nil,
          name: String.t() | nil,
          street: String.t() | nil,
          number: String.t() | nil,
          details: String.t() | nil,
          district: String.t() | nil,
          city: String.t(),
          state: String.t(),
          municipality: String.t()
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      updated_at: map["updatedAt"],
      code: map["code"],
      type: Code.from_map_nullable(map["type"]),
      status: Code.from_map_nullable(map["status"]),
      name: map["name"],
      street: map["street"],
      number: map["number"],
      details: map["details"],
      district: map["district"],
      city: map["city"],
      state: map["state"],
      municipality: map["municipality"]
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
