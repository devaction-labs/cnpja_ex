defmodule Cnpja.V2.TaxRegimeEvent do
  @moduledoc "Event of the tax regime timeline."

  alias Cnpja.V2.Code

  defstruct [:type, :start_date, :end_date, :details]

  @type t :: %__MODULE__{
          type: Code.t() | nil,
          start_date: String.t(),
          end_date: String.t() | nil,
          details: String.t() | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      type: Code.from_map_nullable(map["type"]),
      start_date: map["startDate"],
      end_date: map["endDate"],
      details: map["details"]
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
