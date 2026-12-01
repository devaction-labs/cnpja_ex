defmodule Cnpja.V2.Address do
  @moduledoc "Address (lakehouse or establishment). `coordinates` is only present when requested."

  alias Cnpja.V2.Code
  alias Cnpja.V2.Coordinates

  defstruct [
    :street,
    :number,
    :details,
    :district,
    :city,
    :state,
    :postal_code,
    :municipality,
    :country,
    :coordinates
  ]

  @type t :: %__MODULE__{
          street: String.t() | nil,
          number: String.t() | nil,
          details: String.t() | nil,
          district: String.t() | nil,
          city: String.t() | nil,
          state: String.t() | nil,
          postal_code: String.t() | nil,
          municipality: String.t() | nil,
          country: Code.t() | nil,
          coordinates: Coordinates.t() | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      street: map["street"],
      number: map["number"],
      details: map["details"],
      district: map["district"],
      city: map["city"],
      state: map["state"],
      postal_code: map["postalCode"],
      municipality: map["municipality"],
      country: Code.from_map_nullable(map["country"]),
      coordinates: Coordinates.from_map_nullable(map["coordinates"])
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
