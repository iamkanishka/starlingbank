defmodule StarlingBank.Merchants do
  @moduledoc """
  Merchant enrichment data — merchant details and merchant location/branch
  details associated with card transactions.

  Required scope: `merchant:read`.
  """

  alias StarlingBank.Client
  alias StarlingBank.HTTP.Client, as: HTTP

  @doc "Fetches merchant details by merchant UID."
  @spec get(String.t(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def get(merchant_uid, client \\ nil) do
    HTTP.request(Client.config(client), :get, "/api/v2/merchants/#{merchant_uid}")
  end

  @doc "Fetches a specific merchant location (branch/outlet) by merchant and location UID."
  @spec get_location(String.t(), String.t(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def get_location(merchant_uid, merchant_location_uid, client \\ nil) do
    path = "/api/v2/merchants/#{merchant_uid}/locations/#{merchant_location_uid}"
    HTTP.request(Client.config(client), :get, path)
  end
end
