defmodule Cnpja.V2.Page do
  @moduledoc "Generic cursor-paginated response."

  defstruct [:next_cursor, :limit, :total, records: []]

  @type t(record) :: %__MODULE__{
          next_cursor: String.t() | nil,
          limit: integer() | nil,
          total: integer() | nil,
          records: [record]
        }

  @type t :: t(term())

  @doc false
  @spec from_map(map(), (map() -> record)) :: t(record) when record: term()
  def from_map(map, record_fun) when is_function(record_fun, 1) do
    %__MODULE__{
      next_cursor: map["nextCursor"],
      limit: map["limit"],
      total: map["total"],
      records: Enum.map(map["records"] || [], record_fun)
    }
  end
end
