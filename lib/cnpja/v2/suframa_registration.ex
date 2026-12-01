defmodule Cnpja.V2.SuframaRegistration do
  @moduledoc "Suframa registration."

  alias Cnpja.V2.Address
  alias Cnpja.V2.Code
  alias Cnpja.V2.Email
  alias Cnpja.V2.Phone

  @enforce_keys [:number]
  defstruct [
    :updated_at,
    :number,
    :registration_date,
    :status,
    :has_approved_project,
    :approval_date,
    :address,
    :phones,
    :emails,
    :primary_activity,
    :secondary_activities
  ]

  @type t :: %__MODULE__{
          updated_at: String.t(),
          number: String.t(),
          registration_date: String.t(),
          status: Code.t() | nil,
          has_approved_project: boolean(),
          approval_date: String.t() | nil,
          address: Address.t() | nil,
          phones: [Phone.t()],
          emails: [Email.t()],
          primary_activity: Code.t() | nil,
          secondary_activities: [Code.t()]
        }

  @doc false
  @spec from_map(map()) :: t()
  def from_map(map) do
    %__MODULE__{
      updated_at: map["updatedAt"],
      number: map["number"],
      registration_date: map["registrationDate"],
      status: Code.from_map_nullable(map["status"]),
      has_approved_project: map["hasApprovedProject"],
      approval_date: map["approvalDate"],
      address: Address.from_map_nullable(map["address"]),
      phones: Enum.map(map["phones"] || [], &Phone.from_map/1),
      emails: Enum.map(map["emails"] || [], &Email.from_map/1),
      primary_activity: Code.from_map_nullable(map["primaryActivity"]),
      secondary_activities: Enum.map(map["secondaryActivities"] || [], &Code.from_map/1)
    }
  end

  @doc false
  @spec from_map_nullable(map() | nil) :: t() | nil
  def from_map_nullable(nil), do: nil
  def from_map_nullable(map), do: from_map(map)
end
