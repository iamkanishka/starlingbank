defmodule StarlingBank.AccountHolders do
  @moduledoc """
  Account holder identity — type, name, individual/joint/business details,
  and registered address.

  Required scopes: `account-holder-type:read`, `account-holder-name:read`,
  `customer:read`, `address:read`, `address:edit`, `email:edit`.
  """

  alias StarlingBank.Client
  alias StarlingBank.HTTP.Client, as: HTTP

  @doc "Gets the account holder type (`INDIVIDUAL`, `BUSINESS`, `SOLE_TRADER`, ...)."
  @spec type(Client.t() | keyword() | nil) :: {:ok, map()} | {:error, StarlingBank.Error.t()}
  def type(client \\ nil),
    do: HTTP.request(Client.config(client), :get, "/api/v2/account-holder/type")

  @doc "Gets the account holder's name."
  @spec name(Client.t() | keyword() | nil) :: {:ok, map()} | {:error, StarlingBank.Error.t()}
  def name(client \\ nil),
    do: HTTP.request(Client.config(client), :get, "/api/v2/account-holder/name")

  @doc "Gets individual account holder details (DOB, etc). Only valid for `INDIVIDUAL` account holders."
  @spec individual(Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def individual(client \\ nil),
    do: HTTP.request(Client.config(client), :get, "/api/v2/account-holder/individual")

  @doc "Gets joint account holder details. Only valid for `JOINT` account holders."
  @spec joint(Client.t() | keyword() | nil) :: {:ok, map()} | {:error, StarlingBank.Error.t()}
  def joint(client \\ nil),
    do: HTTP.request(Client.config(client), :get, "/api/v2/account-holder/joint")

  @doc "Gets business account holder details. Only valid for `BUSINESS` account holders."
  @spec business(Client.t() | keyword() | nil) :: {:ok, map()} | {:error, StarlingBank.Error.t()}
  def business(client \\ nil),
    do: HTTP.request(Client.config(client), :get, "/api/v2/account-holder/business")

  @doc "Gets top-level customer details (UID, email, phone) for the authenticated holder."
  @spec customer(Client.t() | keyword() | nil) :: {:ok, map()} | {:error, StarlingBank.Error.t()}
  def customer(client \\ nil),
    do: HTTP.request(Client.config(client), :get, "/api/v2/account-holder")

  @doc "Gets the registered address for the account holder."
  @spec address(Client.t() | keyword() | nil) :: {:ok, map()} | {:error, StarlingBank.Error.t()}
  def address(client \\ nil), do: HTTP.request(Client.config(client), :get, "/api/v2/addresses")

  @doc "Updates the account holder's registered current address (and optionally previous addresses)."
  @spec update_address(map(), Client.t() | keyword() | nil) ::
          {:ok, nil} | {:error, StarlingBank.Error.t()}
  def update_address(attrs, client \\ nil) do
    HTTP.request(Client.config(client), :patch, "/api/v2/addresses", json: attrs)
  end

  @doc "Updates the account holder's email address."
  @spec update_email(String.t(), Client.t() | keyword() | nil) ::
          {:ok, nil} | {:error, StarlingBank.Error.t()}
  def update_email(email, client \\ nil) do
    HTTP.request(Client.config(client), :put, "/api/v2/account-holder/email",
      json: %{email: email}
    )
  end

  @doc "Gets who is authorised to operate the account (useful for joint/business accounts)."
  @spec authorising_individual(Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def authorising_individual(client \\ nil) do
    HTTP.request(Client.config(client), :get, "/api/v2/account-holder/authorising-individual")
  end
end
