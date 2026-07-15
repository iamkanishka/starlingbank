defmodule StarlingBank.Cards do
  @moduledoc """
  Cards — list cards on an account and manage their controls (freeze,
  spending limits, geographic/channel restrictions).

  Required scopes: `card:read`, `card-control:edit`.
  """

  @behaviour StarlingBank.Resource

  alias StarlingBank.Client
  alias StarlingBank.HTTP.Client, as: HTTP
  alias StarlingBank.Resource

  @type t :: %__MODULE__{
          card_uid: String.t(),
          enabled: boolean(),
          card_type: String.t() | nil,
          name_on_card: String.t() | nil
        }

  defstruct [:card_uid, :enabled, :card_type, :name_on_card]

  @impl true
  def cast(map) do
    %__MODULE__{
      card_uid: map["cardUid"],
      enabled: map["enabled"],
      card_type: map["cardType"],
      name_on_card: map["nameOnCard"]
    }
  end

  @doc "Lists all cards on the account holder's accounts."
  @spec list(Client.t() | keyword() | nil) :: {:ok, [t()]} | {:error, StarlingBank.Error.t()}
  def list(client \\ nil) do
    with {:ok, body} <- HTTP.request(Client.config(client), :get, "/api/v2/cards") do
      {:ok, Resource.cast_list(body["cards"], __MODULE__)}
    end
  end

  @doc "Enables a card."
  @spec enable(String.t(), Client.t() | keyword() | nil) ::
          {:ok, nil} | {:error, StarlingBank.Error.t()}
  def enable(card_uid, client \\ nil),
    do: HTTP.request(Client.config(client), :put, "/api/v2/cards/#{card_uid}/control/enable")

  @doc "Disables (freezes) a card."
  @spec disable(String.t(), Client.t() | keyword() | nil) ::
          {:ok, nil} | {:error, StarlingBank.Error.t()}
  def disable(card_uid, client \\ nil),
    do: HTTP.request(Client.config(client), :put, "/api/v2/cards/#{card_uid}/control/disable")

  @doc "Gets the current spending/channel controls for a card."
  @spec controls(String.t(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def controls(card_uid, client \\ nil),
    do: HTTP.request(Client.config(client), :get, "/api/v2/cards/#{card_uid}/controls")

  @doc "Sets a per-transaction spending limit control on a card."
  @spec set_spending_limit(String.t(), pos_integer(), Client.t() | keyword() | nil) ::
          {:ok, nil} | {:error, StarlingBank.Error.t()}
  def set_spending_limit(card_uid, minor_units, client \\ nil) do
    path = "/api/v2/cards/#{card_uid}/controls/spending-limit"
    HTTP.request(Client.config(client), :put, path, json: %{amount: %{minorUnits: minor_units}})
  end

  @doc "Enables/disables a specific channel control (e.g. `:atm`, `:online`, `:mobile_wallet`, `:contactless`, `:pos`, `:gambling`)."
  @spec set_channel_control(String.t(), atom(), boolean(), Client.t() | keyword() | nil) ::
          {:ok, nil} | {:error, StarlingBank.Error.t()}
  def set_channel_control(card_uid, channel, enabled, client \\ nil) do
    path = "/api/v2/cards/#{card_uid}/controls/#{channel(channel)}"
    HTTP.request(Client.config(client), :put, path, json: %{enabled: enabled})
  end

  defp channel(:atm), do: "atm"
  defp channel(:online), do: "ecommerce"
  defp channel(:mobile_wallet), do: "mobile-wallet"
  defp channel(:contactless), do: "contactless"
  defp channel(:pos), do: "pos"
  defp channel(:gambling), do: "gambling"
  defp channel(other) when is_binary(other), do: other
end
