defmodule StarlingBank.CustomerOnboarding do
  @moduledoc """
  Customer onboarding — used by registered Third-Party Providers (TPPs) with
  the `customer-onboarding:write` scope to onboard new customers on
  Starling's behalf via the Onboarding API.

  This requires elevated, individually-approved access and is not available
  to standard developer/sandbox accounts without a partnership agreement.
  """

  alias StarlingBank.Client
  alias StarlingBank.HTTP.Client, as: HTTP

  @doc "Submits a new customer onboarding application. `attrs` mirrors Starling's onboarding payload schema."
  @spec create(map(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def create(attrs, client \\ nil) do
    HTTP.request(Client.config(client), :post, "/api/v2/onboarding/customer", json: attrs)
  end

  @doc "Fetches the status of a previously submitted onboarding application."
  @spec status(String.t(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def status(onboarding_uid, client \\ nil) do
    HTTP.request(Client.config(client), :get, "/api/v2/onboarding/customer/#{onboarding_uid}")
  end
end
