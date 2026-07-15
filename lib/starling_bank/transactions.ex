defmodule StarlingBank.Transactions do
  @moduledoc """
  Transaction feed ("feed items") — the unified view of money movements on
  an account: card payments, transfers, direct debits, etc.

  Required scopes: `transaction:read`, `transaction:edit`.
  """

  @behaviour StarlingBank.Resource

  alias StarlingBank.Client
  alias StarlingBank.HTTP.Client, as: HTTP
  alias StarlingBank.Resource

  @type t :: %__MODULE__{
          feed_item_uid: String.t(),
          amount_minor_units: integer(),
          currency: String.t(),
          direction: String.t(),
          updated_at: DateTime.t() | nil,
          transaction_time: DateTime.t() | nil,
          source: String.t(),
          status: String.t(),
          counter_party_name: String.t() | nil,
          counter_party_type: String.t() | nil,
          reference: String.t() | nil,
          spending_category: String.t() | nil
        }

  defstruct [
    :feed_item_uid,
    :amount_minor_units,
    :currency,
    :direction,
    :updated_at,
    :transaction_time,
    :source,
    :status,
    :counter_party_name,
    :counter_party_type,
    :reference,
    :spending_category
  ]

  @impl true
  def cast(map) do
    %__MODULE__{
      feed_item_uid: map["feedItemUid"],
      amount_minor_units: get_in(map, ["amount", "minorUnits"]),
      currency: get_in(map, ["amount", "currency"]),
      direction: map["direction"],
      updated_at: Resource.cast_datetime(map["updatedAt"]),
      transaction_time: Resource.cast_datetime(map["transactionTime"]),
      source: map["source"],
      status: map["status"],
      counter_party_name: map["counterPartyName"],
      counter_party_type: map["counterPartyType"],
      reference: map["reference"],
      spending_category: map["spendingCategory"]
    }
  end

  @doc "Lists feed items (transactions) for an account's default category, within an optional time range."
  @spec list(String.t(), String.t(), keyword(), Client.t() | keyword() | nil) ::
          {:ok, [t()]} | {:error, StarlingBank.Error.t()}
  def list(account_uid, category_uid, opts \\ [], client \\ nil) do
    query =
      opts
      |> Keyword.take([:changes_since, :min_transaction_timestamp, :max_transaction_timestamp])
      |> Enum.map(fn
        {:changes_since, v} -> {:changesSince, v}
        {:min_transaction_timestamp, v} -> {:minTransactionTimestamp, v}
        {:max_transaction_timestamp, v} -> {:maxTransactionTimestamp, v}
      end)

    path = "/api/v2/feed/account/#{account_uid}/category/#{category_uid}"

    with {:ok, body} <- HTTP.request(Client.config(client), :get, path, query: query) do
      {:ok, Resource.cast_list(body["feedItems"], __MODULE__)}
    end
  end

  @doc "Fetches a single feed item by UID."
  @spec get(String.t(), String.t(), String.t(), Client.t() | keyword() | nil) ::
          {:ok, t()} | {:error, StarlingBank.Error.t()}
  def get(account_uid, category_uid, feed_item_uid, client \\ nil) do
    path = "/api/v2/feed/account/#{account_uid}/category/#{category_uid}/#{feed_item_uid}"

    with {:ok, body} <- HTTP.request(Client.config(client), :get, path) do
      {:ok, cast(body)}
    end
  end

  @doc "Updates user-editable metadata (e.g. spending category, notes) on a feed item."
  @spec update_metadata(String.t(), String.t(), map(), Client.t() | keyword() | nil) ::
          {:ok, nil} | {:error, StarlingBank.Error.t()}
  def update_metadata(account_uid, feed_item_uid, attrs, client \\ nil) do
    path = "/api/v2/feed/account/#{account_uid}/#{feed_item_uid}/metadata"
    HTTP.request(Client.config(client), :put, path, json: attrs)
  end

  @doc "Attaches a receipt to a feed item. `attrs` should match Starling's receipt schema."
  @spec attach_receipt(String.t(), map(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def attach_receipt(feed_item_uid, attrs, client \\ nil) do
    HTTP.request(Client.config(client), :put, "/api/v2/feed/receipt/#{feed_item_uid}",
      json: attrs
    )
  end

  @doc "Downloads a feed item attachment's binary content."
  @spec attachment(String.t(), Client.t() | keyword() | nil) ::
          {:ok, binary()} | {:error, StarlingBank.Error.t()}
  def attachment(attachment_uid, client \\ nil) do
    HTTP.request(Client.config(client), :get, "/api/v2/feed/attachment/#{attachment_uid}")
  end

  @doc "Downloads a statement as PDF (binary) for the given date range."
  @spec statement_pdf(String.t(), Date.t(), Date.t(), Client.t() | keyword() | nil) ::
          {:ok, binary()} | {:error, StarlingBank.Error.t()}
  def statement_pdf(account_uid, from, to, client \\ nil) do
    path = "/api/v2/accounts/#{account_uid}/statement/downloadForDateRange"

    HTTP.request(Client.config(client), :get, path,
      query: [start: Date.to_iso8601(from), end: Date.to_iso8601(to)]
    )
  end

  @doc "Downloads a statement as CSV for the given date range."
  @spec statement_csv(String.t(), Date.t(), Date.t(), Client.t() | keyword() | nil) ::
          {:ok, binary()} | {:error, StarlingBank.Error.t()}
  def statement_csv(account_uid, from, to, client \\ nil) do
    path = "/api/v2/accounts/#{account_uid}/statement/downloadForDateRange/csv"

    HTTP.request(Client.config(client), :get, path,
      query: [start: Date.to_iso8601(from), end: Date.to_iso8601(to)]
    )
  end
end
