defmodule Cnpja.V2Test do
  use ExUnit.Case, async: true
  use Cnpja.BypassHelpers

  alias Cnpja.V2

  @tax_id "37335118000180"

  defp opts(bypass, extra \\ []), do: Keyword.merge([base_url: base_url(bypass)], extra)

  defp establishment_json, do: %{"taxId" => @tax_id, "tradeName" => "EXEMPLO"}

  defp list_json,
    do: %{"id" => "abc", "type" => "ESTABLISHMENT", "name" => "Clients", "size" => 1}

  # Expects one request, runs `check` with the conn (query params fetched), replies JSON.
  defp expect_json(bypass, method, path, status, body, check) do
    Bypass.expect_once(bypass, method, path, fn conn ->
      conn = Plug.Conn.fetch_query_params(conn)
      check.(conn)

      conn
      |> Plug.Conn.put_resp_content_type("application/json")
      |> Plug.Conn.send_resp(status, Jason.encode!(body))
    end)
  end

  defp read_json(conn) do
    {:ok, raw, _} = Plug.Conn.read_body(conn)
    Jason.decode!(raw)
  end

  describe "establishments" do
    test "get_establishment", %{bypass: bypass} do
      stub(bypass, "GET", "/v2/establishments/#{@tax_id}", 200, establishment_json())

      assert {:ok, %Cnpja.V2.Establishment{tax_id: @tax_id, trade_name: "EXEMPLO"}} =
               V2.get_establishment(@tax_id, opts(bypass))
    end

    test "search_establishments returns a Page", %{bypass: bypass} do
      stub(bypass, "GET", "/v2/establishments", 200, %{
        "nextCursor" => "c",
        "limit" => 10,
        "total" => 1,
        "records" => [establishment_json()]
      })

      assert {:ok,
              %Cnpja.V2.Page{
                next_cursor: "c",
                total: 1,
                records: [%Cnpja.V2.Establishment{tax_id: @tax_id}]
              }} = V2.search_establishments(opts(bypass))
    end

    test "dossier, map and street view return binaries", %{bypass: bypass} do
      stub_binary(bypass, "GET", "/v2/establishments/#{@tax_id}/dossier", 200, "%PDF")
      assert {:ok, "%PDF"} = V2.get_establishment_dossier(@tax_id, opts(bypass))

      stub_binary(bypass, "GET", "/v2/establishments/#{@tax_id}/map", 200, <<1, 2>>)
      assert {:ok, <<1, 2>>} = V2.get_establishment_map(@tax_id, opts(bypass, type: "HYBRID"))

      stub_binary(bypass, "GET", "/v2/establishments/#{@tax_id}/street-view", 200, <<3>>)
      assert {:ok, <<3>>} = V2.get_establishment_street_view(@tax_id, opts(bypass))
    end

    test "dossier passes certificates and max_age", %{bypass: bypass} do
      Bypass.expect_once(bypass, "GET", "/v2/establishments/#{@tax_id}/dossier", fn conn ->
        conn = Plug.Conn.fetch_query_params(conn)
        assert conn.query_params["certificates"] == "RFB_REGISTRATION,RFB_PARTNERS"
        assert conn.query_params["maxAge"] == "10d"
        Plug.Conn.send_resp(conn, 200, "pdf")
      end)

      assert {:ok, "pdf"} =
               V2.get_establishment_dossier(
                 @tax_id,
                 opts(bypass, certificates: ["RFB_REGISTRATION", "RFB_PARTNERS"], max_age: 10)
               )
    end
  end

  describe "individuals, companies, people, postal codes" do
    test "get_individual and dossier", %{bypass: bypass} do
      stub(bypass, "GET", "/v2/individuals/96419512034", 200, %{
        "taxId" => "96419512034",
        "legalName" => "FULANO"
      })

      assert {:ok, %Cnpja.V2.Individual{tax_id: "96419512034", legal_name: "FULANO"}} =
               V2.get_individual("96419512034", opts(bypass))

      stub_binary(bypass, "GET", "/v2/individuals/96419512034/dossier", 200, "pdf")
      assert {:ok, "pdf"} = V2.get_individual_dossier("96419512034", opts(bypass))
    end

    test "get_company", %{bypass: bypass} do
      stub(bypass, "GET", "/v2/companies/37335118", 200, %{"id" => "37335118"})
      assert {:ok, %Cnpja.V2.Company{id: "37335118"}} = V2.get_company("37335118", opts(bypass))
    end

    test "get_person and search_people", %{bypass: bypass} do
      stub(bypass, "GET", "/v2/people/p1", 200, %{"id" => "p1", "legalName" => "ANA"})
      assert {:ok, %Cnpja.V2.Person{id: "p1"}} = V2.get_person("p1", opts(bypass))

      stub(bypass, "GET", "/v2/people", 200, %{"records" => [%{"id" => "p1"}]})

      assert {:ok, %Cnpja.V2.Page{records: [%Cnpja.V2.Person{id: "p1"}]}} =
               V2.search_people(opts(bypass))
    end

    test "get_postal_code and search_postal_codes", %{bypass: bypass} do
      stub(bypass, "GET", "/v2/postal-codes/01452922", 200, %{"code" => "01452922"})

      assert {:ok, %Cnpja.V2.PostalCode{code: "01452922"}} =
               V2.get_postal_code("01452922", opts(bypass))

      stub(bypass, "GET", "/v2/postal-codes", 200, %{"records" => [%{"code" => "01452922"}]})

      assert {:ok, %Cnpja.V2.Page{records: [%Cnpja.V2.PostalCode{code: "01452922"}]}} =
               V2.search_postal_codes(opts(bypass, state_in: ["SP"]))
    end
  end

  describe "lists" do
    test "create_list sends camelCase body with default type", %{bypass: bypass} do
      expect_json(bypass, "POST", "/v2/lists", 201, list_json(), fn conn ->
        assert read_json(conn) == %{
                 "name" => "Clients",
                 "type" => "ESTABLISHMENT",
                 "items" => [@tax_id]
               }
      end)

      assert {:ok, %Cnpja.V2.List{id: "abc", name: "Clients"}} =
               V2.create_list([name: "Clients", items: [@tax_id]], opts(bypass))
    end

    test "create_list accepts a map and SDK opts mixed into attrs", %{bypass: bypass} do
      Bypass.expect_once(bypass, "POST", "/v2/lists", fn conn ->
        assert Plug.Conn.get_req_header(conn, "authorization") == ["other-key"]
        assert %{"name" => "X", "type" => "ESTABLISHMENT"} = body = read_json(conn)
        refute Map.has_key?(body, "api_key")

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.send_resp(201, Jason.encode!(list_json()))
      end)

      assert {:ok, %Cnpja.V2.List{}} =
               V2.create_list(%{
                 name: "X",
                 type: :ESTABLISHMENT,
                 api_key: "other-key",
                 base_url: base_url(bypass)
               })
    end

    test "create_list rejects unknown attributes" do
      assert_raise ArgumentError, ~r/unknown list attribute :title/, fn ->
        V2.create_list(title: "x")
      end
    end

    test "update_list PATCHes name, items and operation", %{bypass: bypass} do
      expect_json(bypass, "PATCH", "/v2/lists/abc", 200, list_json(), fn conn ->
        assert read_json(conn) == %{"items" => [@tax_id], "operation" => "ADD"}
      end)

      assert {:ok, %Cnpja.V2.List{id: "abc"}} =
               V2.update_list("abc", [items: [@tax_id], operation: "ADD"], opts(bypass))
    end

    test "search_lists and get_list", %{bypass: bypass} do
      expect_json(bypass, "GET", "/v2/lists", 200, %{"records" => [list_json()]}, fn conn ->
        assert conn.query_params["sort"] == "name"
        assert conn.query_params["order"] == "ASC"
      end)

      assert {:ok, %Cnpja.V2.Page{records: [%Cnpja.V2.List{id: "abc"}]}} =
               V2.search_lists(opts(bypass, sort: "name", order: :ASC))

      stub(bypass, "GET", "/v2/lists/abc", 200, list_json())
      assert {:ok, %Cnpja.V2.List{id: "abc"}} = V2.get_list("abc", opts(bypass))
    end

    test "delete_list returns :ok on 204", %{bypass: bypass} do
      stub_empty(bypass, "DELETE", "/v2/lists/abc", 204)
      assert :ok = V2.delete_list("abc", opts(bypass))
    end

    test "delete_list returns the error", %{bypass: bypass} do
      stub(bypass, "DELETE", "/v2/lists/abc", 404, %{"code" => "LIST_NOT_FOUND"})

      assert {:error, %Cnpja.Error{status: 404, code: "LIST_NOT_FOUND"}} =
               V2.delete_list("abc", opts(bypass))
    end
  end

  describe "query options" do
    test "translates atoms, lists, max_age and enums", %{bypass: bypass} do
      expect_json(bypass, "GET", "/v2/establishments/#{@tax_id}", 200, establishment_json(), fn
        conn ->
          q = conn.query_params
          assert q["expand"] == "company.taxRegime,stateRegistry"
          assert q["maxAge"] == "45d"
          assert q["company.taxRegime.view"] == "DETAILED"
          assert q["company.taxRegime.maxAge"] == "12h"
          assert q["stateRegistry.states"] == "SP,RJ"
          assert q["stateRegistry.maxAge"] == "2d"
          refute Map.has_key?(q, "api_key")
          refute Map.has_key?(q, "base_url")
      end)

      assert {:ok, _} =
               V2.get_establishment(
                 @tax_id,
                 opts(bypass,
                   expand: [:"company.taxRegime", "stateRegistry"],
                   max_age: 45,
                   company_tax_regime_view: :DETAILED,
                   company_tax_regime_max_age: "12h",
                   state_registry_states: ["SP", "RJ"],
                   state_registry_max_age: 2
                 )
               )
    end

    test "search filters with dotted names", %{bypass: bypass} do
      expect_json(bypass, "GET", "/v2/establishments", 200, %{"records" => []}, fn conn ->
        q = conn.query_params
        assert q["company.legalName.some"] == "banco"
        assert q["phones.gte"] == "1"
        assert q["address.state.in"] == "SP,MG"
        assert q["limit"] == "5"
        assert q["cursor"] == "abc"
        refute Map.has_key?(q, "search")
      end)

      assert {:ok, %Cnpja.V2.Page{records: []}} =
               V2.search_establishments(
                 opts(bypass,
                   company_legal_name_some: "banco",
                   phones_gte: 1,
                   address_state_in: ["SP", "MG"],
                   limit: 5,
                   cursor: "abc",
                   search: nil
                 )
               )
    end

    test "string keys pass through literally", %{bypass: bypass} do
      expect_json(bypass, "GET", "/v2/establishments", 200, %{"records" => []}, fn conn ->
        assert conn.query_params["some.newParam"] == "x,y"
        assert conn.query_params["maxAge"] == "7"
      end)

      assert {:ok, _} =
               V2.search_establishments(
                 [{"some.newParam", ["x", "y"]}, {"maxAge", 7}] ++ opts(bypass)
               )
    end

    test "unknown atom key raises ArgumentError" do
      assert_raise ArgumentError, ~r/unknown Cnpja.V2 option :bogus/, fn ->
        V2.get_establishment(@tax_id, bogus: 1)
      end

      assert_raise ArgumentError, fn -> V2.search_people(simples: true) end
    end
  end

  describe "headers" do
    test "Authorization has no Bearer prefix; no Accept-Language by default", %{bypass: bypass} do
      Bypass.expect_once(bypass, "GET", "/v2/companies/37335118", fn conn ->
        assert Plug.Conn.get_req_header(conn, "authorization") == ["test-key"]
        assert Plug.Conn.get_req_header(conn, "accept-language") == []

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.send_resp(200, Jason.encode!(%{"id" => "37335118"}))
      end)

      assert {:ok, _} = V2.get_company("37335118", opts(bypass))
    end

    test "sends Accept-Language from the option", %{bypass: bypass} do
      Bypass.expect_once(bypass, "GET", "/v2/companies/37335118", fn conn ->
        assert Plug.Conn.get_req_header(conn, "accept-language") == ["en-US"]
        assert conn.query_string == ""

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.send_resp(200, Jason.encode!(%{"id" => "37335118"}))
      end)

      assert {:ok, _} = V2.get_company("37335118", opts(bypass, accept_language: "en-US"))
    end
  end

  describe "206" do
    test "partial establishment is a success", %{bypass: bypass} do
      stub(bypass, "GET", "/v2/establishments/#{@tax_id}", 206, establishment_json())

      assert {:ok, %Cnpja.V2.Establishment{tax_id: @tax_id}} =
               V2.get_establishment(@tax_id, opts(bypass))
    end

    test "partial dossier returns the binary", %{bypass: bypass} do
      stub_binary(bypass, "GET", "/v2/establishments/#{@tax_id}/dossier", 206, "partial-pdf")
      assert {:ok, "partial-pdf"} = V2.get_establishment_dossier(@tax_id, opts(bypass))
    end
  end

  describe "errors" do
    test "404 with string code and trace_id", %{bypass: bypass} do
      stub(bypass, "GET", "/v2/establishments/#{@tax_id}", 404, %{
        "status" => 404,
        "code" => "ESTABLISHMENT_NOT_FOUND",
        "message" => "Not found",
        "traceId" => "trace-1"
      })

      assert {:error,
              %Cnpja.Error{
                status: 404,
                code: "ESTABLISHMENT_NOT_FOUND",
                message: "Not found",
                trace_id: "trace-1"
              }} = V2.get_establishment(@tax_id, opts(bypass))
    end

    test "400 with per-field errors", %{bypass: bypass} do
      stub(bypass, "GET", "/v2/establishments", 400, %{
        "status" => 400,
        "code" => "VALIDATION_ERROR",
        "message" => "Invalid",
        "traceId" => "t2",
        "errors" => [%{"field" => "limit", "code" => "TOO_BIG", "message" => "max 1000"}]
      })

      assert {:error,
              %Cnpja.Error{
                status: 400,
                code: "VALIDATION_ERROR",
                trace_id: "t2",
                errors: [%{field: "limit", code: "TOO_BIG", message: "max 1000"}]
              }} = V2.search_establishments(opts(bypass, limit: 5000))
    end

    test "402 keeps string code", %{bypass: bypass} do
      stub(bypass, "GET", "/v2/companies/37335118", 402, %{
        "status" => 402,
        "code" => "INSUFFICIENT_CREDITS",
        "message" => "No credits",
        "traceId" => "t3"
      })

      assert {:error, %Cnpja.Error{status: 402, code: "INSUFFICIENT_CREDITS", trace_id: "t3"}} =
               V2.get_company("37335118", opts(bypass))
    end

    test "429 with string code", %{bypass: bypass} do
      stub(bypass, "GET", "/v2/companies/37335118", 429, %{
        "code" => "RATE_LIMIT_EXCEEDED",
        "message" => "slow down",
        "traceId" => "t4"
      })

      assert {:error, %Cnpja.Error{status: 429, code: "RATE_LIMIT_EXCEEDED", trace_id: "t4"}} =
               V2.get_company("37335118", opts(bypass))
    end

    test "error from a binary endpoint is parsed", %{bypass: bypass} do
      stub(bypass, "GET", "/v2/establishments/#{@tax_id}/map", 401, %{
        "code" => "API_KEY_INVALID",
        "message" => "bad key"
      })

      assert {:error, %Cnpja.Error{status: 401, code: "API_KEY_INVALID"}} =
               V2.get_establishment_map(@tax_id, opts(bypass))
    end
  end

  describe "v1 errors keep working" do
    test "integer code and 429 required/remaining", %{bypass: bypass} do
      stub(bypass, "GET", "/office/#{@tax_id}", 429, %{
        "code" => 4290,
        "message" => "Too many",
        "required" => 5,
        "remaining" => 1
      })

      assert {:error,
              %Cnpja.Error{
                status: 429,
                code: 4290,
                required: 5,
                remaining: 1,
                trace_id: nil,
                errors: nil
              }} = Cnpja.get_office(@tax_id, base_url: base_url(bypass))
    end

    test "v1 400 keeps constraints" do
      error =
        Cnpja.Error.from_response(400, %{
          "code" => 400,
          "message" => "bad",
          "constraints" => ["a"]
        })

      assert %Cnpja.Error{code: 400, constraints: ["a"], errors: nil} = error
    end
  end
end

defmodule Cnpja.V2ConfigTest do
  use ExUnit.Case, async: false
  use Cnpja.BypassHelpers

  describe "application env" do
    test "sends Accept-Language from application env", %{bypass: bypass} do
      Application.put_env(:cnpja_ex, :accept_language, "pt-BR")
      on_exit(fn -> Application.delete_env(:cnpja_ex, :accept_language) end)

      Bypass.expect_once(bypass, "GET", "/v2/companies/37335118", fn conn ->
        assert Plug.Conn.get_req_header(conn, "accept-language") == ["pt-BR"]

        conn
        |> Plug.Conn.put_resp_content_type("application/json")
        |> Plug.Conn.send_resp(200, Jason.encode!(%{"id" => "37335118"}))
      end)

      assert {:ok, _} = Cnpja.V2.get_company("37335118", base_url: base_url(bypass))
    end
  end
end
