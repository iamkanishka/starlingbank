defmodule StarlingBank.Accounts do
  @moduledoc """
  Accounts — list the account holder's bank accounts, fetch account
  identifiers (sort code / account number, IBAN), and confirmation of funds.

  Required scopes: `account:read`, `account-list:read`, `account-identifier:read`,
  `confirmation-of-funds:read`.
  """

  @behaviour StarlingBank.Resource

  alias StarlingBank.Client
  alias StarlingBank.HTTP.Client, as: HTTP
  alias StarlingBank.Resource

  @type t :: %__MODULE__{
          account_uid: String.t(),
          account_type: String.t(),
          default_category: String.t(),
          currency: String.t(),
          created_at: DateTime.t() | nil,
          name: String.t() | nil
        }

  defstruct [:account_uid, :account_type, :default_category, :currency, :created_at, :name]

  @impl true
  def cast(map) do
    %__MODULE__{
      account_uid: map["accountUid"],
      account_type: map["accountType"],
      default_category: map["defaultCategory"],
      currency: map["currency"],
      created_at: Resource.cast_datetime(map["createdAt"]),
      name: map["name"]
    }
  end

  @doc "Lists all accounts belonging to the authenticated account holder."
  @spec list(Client.t() | keyword() | nil) :: {:ok, [t()]} | {:error, StarlingBank.Error.t()}
  def list(client \\ nil) do
    with {:ok, body} <- HTTP.request(Client.config(client), :get, "/api/v2/accounts") do
      {:ok, Resource.cast_list(body["accounts"], __MODULE__)}
    end
  end

  @doc "Fetches a single account by UID."
  @spec get(String.t(), Client.t() | keyword() | nil) ::
          {:ok, t()} | {:error, StarlingBank.Error.t()}
  def get(account_uid, client \\ nil) do
    with {:ok, body} <-
           HTTP.request(Client.config(client), :get, "/api/v2/accounts/#{account_uid}") do
      {:ok, cast(body)}
    end
  end

  @doc "Gets the account and bank identifiers (sort code / account number, IBAN, BIC) for an account."
  @spec identifiers(String.t(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def identifiers(account_uid, client \\ nil) do
    HTTP.request(Client.config(client), :get, "/api/v2/accounts/#{account_uid}/identifiers")
  end

  @doc "Gets the confirmation of funds for an account (is `target_amount_in_minor_units` available?)."
  @spec confirmation_of_funds(String.t(), pos_integer(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def confirmation_of_funds(account_uid, target_amount_in_minor_units, client \\ nil) do
    HTTP.request(
      Client.config(client),
      :get,
      "/api/v2/accounts/#{account_uid}/confirmation-of-funds",
      query: [targetAmountInMinorUnits: target_amount_in_minor_units]
    )
  end
end
