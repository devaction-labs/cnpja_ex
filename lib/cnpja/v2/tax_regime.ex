defmodule Cnpja.V2.TaxRegime do
  @moduledoc "Company tax regime. `timeline` is nil unless requested."

  alias Cnpja.V2.Code
  alias Cnpja.V2.TaxRegimeEvent

  @enforce_keys [:updated_at]
  defstruct [
    :updated_at,
    :type,
    :simples_nacional_start_date,
    :simei_start_date,
    :regular_ibs_start_date,
    :regular_cbs_start_date,
    :timeline
  ]

  @type t :: %__MODULE__{
          updated_at: String.t(),
          type: Code.t() | nil,
          simples_nacional_start_date: String.t() | nil,
          simei_start_date: String.t() | nil,
          regular_ibs_start_date: String.t() | nil,
          regular_cbs_start_date: String.t() | nil,
          timeline: [TaxRegimeEvent.t()] | nil
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      updated_at: map["updatedAt"],
      type: Code.from_map_nullable(map["type"]),
      simples_nacional_start_date: map["simplesNacionalStartDate"],
      simei_start_date: map["simeiStartDate"],
      regular_ibs_start_date: map["regularIbsStartDate"],
      regular_cbs_start_date: map["regularCbsStartDate"],
      timeline: map_list(map["timeline"], &TaxRegimeEvent.from_map/1)
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)

  defp map_list(nil, _fun), do: nil
  defp map_list(list, fun) when is_list(list), do: Enum.map(list, fun)
end
