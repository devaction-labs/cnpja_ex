defmodule Cnpja.V2.StructsTest do
  use ExUnit.Case, async: true

  alias Cnpja.V2

  defp code(c, l), do: %{"code" => c, "label" => l}

  defp address do
    %{
      "street" => "Av Paulista",
      "number" => "1000",
      "details" => nil,
      "district" => "Bela Vista",
      "city" => "São Paulo",
      "state" => "SP",
      "postalCode" => "01310100",
      "municipality" => "3550308",
      "country" => code("76", "Brasil")
    }
  end

  defp establishment do
    %{
      "updatedAt" => "2026-01-01T00:00:00.000Z",
      "taxId" => "00000000000191",
      "incorporationDate" => "1966-08-01",
      "company" => %{
        "id" => "00000000",
        "legalName" => "ACME LTDA",
        "shareCapital" => 1000.5,
        "legalNature" => code("2062", "Sociedade Empresária Limitada"),
        "size" => code("05", "Demais"),
        "partners" => [
          %{
            "role" => code("49", "Sócio-Administrador"),
            "admissionDate" => nil,
            "person" => %{
              "id" => "p1",
              "type" => code("NATURAL", "Pessoa Física"),
              "legalName" => "FULANO",
              "taxId" => "***123456**",
              "domicileCountry" => code("76", "Brasil"),
              "ageGroup" => "31-40"
            }
          }
        ]
      },
      "type" => code("1", "Matriz"),
      "tradeName" => nil,
      "statusDate" => "2005-11-03",
      "status" => code("2", "Ativa"),
      "address" =>
        Map.put(address(), "coordinates", %{
          "latitude" => -23.5,
          "longitude" => -46.6,
          "precision" => "ROOFTOP"
        }),
      "phones" => [%{"number" => "1133334444", "type" => code("LANDLINE", "Fixo")}],
      "emails" => [%{"address" => "a@b.com", "type" => code("CORPORATE", "Corporativo")}],
      "primaryActivity" => code("6201501", "Desenvolvimento de software"),
      "secondaryActivities" => []
    }
  end

  test "Establishment with all expands" do
    map =
      establishment()
      |> put_in(["company", "taxRegime"], %{
        "updatedAt" => "2026-01-01",
        "type" => code("SIMPLES", "Simples Nacional"),
        "simplesNacionalStartDate" => "2020-01-01",
        "simeiStartDate" => nil,
        "timeline" => [
          %{
            "type" => code("SIMPLES_IN", "Entrada"),
            "startDate" => "2020-01-01",
            "endDate" => nil,
            "details" => nil
          }
        ]
      })
      |> Map.put("stateRegistry", %{
        "updatedAt" => "2026-01-01",
        "registrations" => [
          %{
            "updatedAt" => "2026-01-01",
            "number" => "123",
            "state" => "SP",
            "type" => code("IE", "Normal"),
            "statusDate" => "2010-01-01",
            "isEnabled" => true,
            "hasRestriction" => false,
            "activityEndDate" => nil,
            "address" => address(),
            "primaryActivity" => code("6201501", "Software"),
            "authorizedTaxDocuments" => [code("NFE", "NF-e")]
          }
        ],
        "taxRestrictions" => [%{"issuer" => "BA", "recipient" => "SP"}]
      })
      |> Map.put("suframa", %{
        "updatedAt" => "2026-01-01",
        "registrations" => [
          %{
            "updatedAt" => "2026-01-01",
            "number" => "999",
            "registrationDate" => "2000-01-01",
            "status" => code("ACTIVE", "Ativa"),
            "hasApprovedProject" => true,
            "approvalDate" => nil,
            "address" => address(),
            "phones" => [],
            "emails" => [],
            "primaryActivity" => code("1", "x"),
            "secondaryActivities" => []
          }
        ]
      })

    e = V2.Establishment.from_map(map)
    assert e.tax_id == "00000000000191"
    assert e.trade_name == nil
    assert %V2.Code{code: "1", label: "Matriz"} = e.type

    assert e.address.coordinates == %V2.Coordinates{
             latitude: -23.5,
             longitude: -46.6,
             precision: "ROOFTOP"
           }

    assert e.address.country.code == "76"
    assert [%V2.Phone{number: "1133334444", type: %V2.Code{code: "LANDLINE"}}] = e.phones
    assert [%V2.Email{address: "a@b.com"}] = e.emails
    assert e.secondary_activities == []
    assert %V2.EstablishmentCompany{share_capital: 1000.5} = e.company

    assert [%V2.Partner{person: %V2.PartnerPerson{age_group: "31-40"}, legal_representative: nil}] =
             e.company.partners

    assert %V2.TaxRegime{simei_start_date: nil, regular_ibs_start_date: nil} =
             e.company.tax_regime

    assert [%V2.TaxRegimeEvent{start_date: "2020-01-01", end_date: nil}] =
             e.company.tax_regime.timeline

    assert %V2.StateRegistry{} = e.state_registry
    assert [%V2.TaxRestriction{issuer: "BA", recipient: "SP"}] = e.state_registry.tax_restrictions
    [reg] = e.state_registry.registrations
    assert %V2.StateRegistration{is_enabled: true, has_restriction: false} = reg
    assert reg.has_exceeded_sublimit == nil
    assert [%V2.Code{code: "NFE"}] = reg.authorized_tax_documents

    assert %V2.Suframa{registrations: [%V2.SuframaRegistration{has_approved_project: true}]} =
             e.suframa
  end

  test "Establishment without expands keeps nil" do
    e = V2.Establishment.from_map(establishment() |> put_in(["address", "coordinates"], nil))
    assert e.state_registry == nil
    assert e.suframa == nil
    assert e.address.coordinates == nil
    assert e.company.tax_regime == nil
  end

  test "TaxRegime without timeline keeps nil" do
    t = V2.TaxRegime.from_map(%{"updatedAt" => "x", "type" => code("A", "B")})
    assert t.timeline == nil
    assert V2.TaxRegime.from_map(%{"updatedAt" => "x", "timeline" => []}).timeline == []
  end

  test "Company" do
    c =
      V2.Company.from_map(%{
        "updatedAt" => "2026-01-01",
        "id" => "00000000",
        "legalName" => "ACME",
        "shareCapital" => 10,
        "legalNature" => code("2062", "Ltda"),
        "size" => code("05", "Demais"),
        "federativeEntity" => nil,
        "taxRegime" => %{"updatedAt" => "x", "type" => code("S", "Simples")},
        "partners" => [],
        "establishments" => [
          %{
            "updatedAt" => "x",
            "id" => "e1",
            "taxId" => "00000000000191",
            "incorporationDate" => "1966-08-01",
            "type" => code("1", "Matriz"),
            "tradeName" => "ACME",
            "statusDate" => "2005-11-03",
            "status" => code("2", "Ativa"),
            "address" => address(),
            "primaryActivity" => code("1", "x")
          }
        ]
      })

    assert c.federative_entity == nil
    assert c.partners == []

    assert [%V2.EstablishmentRef{tax_id: "00000000000191", special_status: nil}] =
             c.establishments

    assert %V2.TaxRegime{timeline: nil} = c.tax_regime
  end

  test "Person" do
    p =
      V2.Person.from_map(%{
        "updatedAt" => "x",
        "id" => "p1",
        "type" => code("NATURAL", "PF"),
        "legalName" => "FULANO",
        "taxId" => nil,
        "domicileCountry" => code("76", "Brasil"),
        "participations" => [
          %{
            "role" => code("49", "Sócio"),
            "admissionDate" => "2020-01-01",
            "company" => %{
              "updatedAt" => "x",
              "id" => "00000000",
              "legalName" => "ACME",
              "shareCapital" => 1,
              "legalNature" => code("1", "a"),
              "size" => code("2", "b")
            }
          }
        ]
      })

    assert p.tax_id == nil

    assert [%V2.Participation{company: %V2.ParticipationCompany{id: "00000000"}}] =
             p.participations
  end

  test "Individual" do
    i =
      V2.Individual.from_map(%{
        "updatedAt" => "x",
        "taxId" => "12345678901",
        "legalName" => "FULANO"
      })

    assert i.tax_id == "12345678901"
    assert i.state_registry == nil
    assert i.suframa == nil
  end

  test "PostalCode" do
    pc =
      V2.PostalCode.from_map(%{
        "updatedAt" => "x",
        "code" => "01310100",
        "type" => code("STREET", "Logradouro"),
        "status" => code("OK", "Ok"),
        "name" => nil,
        "street" => "Av Paulista",
        "number" => nil,
        "details" => nil,
        "district" => "Bela Vista",
        "city" => "São Paulo",
        "state" => "SP",
        "municipality" => "3550308"
      })

    assert pc.code == "01310100"
    assert pc.type.code == "STREET"
    assert pc.name == nil
  end

  test "List and Page" do
    l = %{
      "id" => "l1",
      "type" => "CNPJ",
      "name" => "Minha lista",
      "size" => 3,
      "createdAt" => "a",
      "updatedAt" => "b"
    }

    assert %V2.List{id: "l1", size: 3} = V2.List.from_map(l)

    page =
      V2.Page.from_map(
        %{"total" => 1, "limit" => 10, "nextCursor" => nil, "records" => [l]},
        &V2.List.from_map/1
      )

    assert %V2.Page{
             total: 1,
             limit: 10,
             next_cursor: nil,
             records: [%V2.List{name: "Minha lista"}]
           } = page
  end
end
