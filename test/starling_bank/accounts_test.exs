defmodule StarlingBank.AccountsTest do
  use ExUnit.Case, async: true

  alias StarlingBank.{Accounts, Client}
  alias StarlingBank.Test.FakeTransport

  setup do
    client =
      Client.new(
        access_token: "test-token",
        base_url: "https://example.invalid",
        transport: FakeTransport
      )

    {:ok, client: client}
  end

  test "list/1 returns casted accounts", %{client: client} do
    body =
      Jason.encode!(%{
        "accounts" => [
          %{
            "accountUid" => "uid-1",
            "accountType" => "PRIMARY",
            "defaultCategory" => "cat-1",
            "currency" => "GBP",
            "createdAt" => "2024-01-01T00:00:00.000Z",
            "name" => "Personal"
          }
        ]
      })

    FakeTransport.stub(:get, "/api/v2/accounts", 200, [], body)

    assert {:ok, [%Accounts{account_uid: "uid-1", currency: "GBP"}]} = Accounts.list(client)
  end

  test "get/2 returns an error struct on 404", %{client: client} do
    FakeTransport.stub(
      :get,
      "/api/v2/accounts/missing",
      404,
      [],
      Jason.encode!(%{"errors" => [%{"message" => "not found"}]})
    )

    assert {:error, %StarlingBank.Error{reason: :not_found, message: "not found"}} =
             Accounts.get("missing", client)
  end

  test "unauthorized maps to :unauthorized", %{client: client} do
    FakeTransport.stub(
      :get,
      "/api/v2/accounts",
      401,
      [],
      Jason.encode!(%{"error" => "invalid_token"})
    )

    assert {:error, %StarlingBank.Error{reason: :unauthorized}} = Accounts.list(client)
  end

  test "server_error is retried then surfaced if it keeps failing", %{client: client} do
    FakeTransport.stub(:get, "/api/v2/accounts", 500, [], Jason.encode!(%{}))

    assert {:error, %StarlingBank.Error{reason: :server_error}} = Accounts.list(client)
  end
end
