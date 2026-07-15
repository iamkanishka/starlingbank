defmodule StarlingBank.SavingsGoals do
  @moduledoc """
  Savings Goals — create, fund, withdraw from, and delete savings pots
  attached to an account.

  Required scopes: `savings-goal:read`, `savings-goal:create`, `savings-goal:delete`,
  `savings-goal-transfer:read`, `savings-goal-transfer:create`, `savings-goal-transfer:delete`.
  """

  @behaviour StarlingBank.Resource

  alias StarlingBank.Client
  alias StarlingBank.HTTP.Client, as: HTTP
  alias StarlingBank.Resource

  @type t :: %__MODULE__{
          savings_goal_uid: String.t(),
          name: String.t(),
          target_minor_units: integer() | nil,
          target_currency: String.t() | nil,
          total_saved_minor_units: integer(),
          total_saved_currency: String.t(),
          saved_percentage: integer() | nil,
          state: String.t()
        }

  defstruct [
    :savings_goal_uid,
    :name,
    :target_minor_units,
    :target_currency,
    :total_saved_minor_units,
    :total_saved_currency,
    :saved_percentage,
    :state
  ]

  @impl true
  def cast(map) do
    %__MODULE__{
      savings_goal_uid: map["savingsGoalUid"],
      name: map["name"],
      target_minor_units: get_in(map, ["target", "minorUnits"]),
      target_currency: get_in(map, ["target", "currency"]),
      total_saved_minor_units: get_in(map, ["totalSaved", "minorUnits"]),
      total_saved_currency: get_in(map, ["totalSaved", "currency"]),
      saved_percentage: map["savedPercentage"],
      state: map["state"]
    }
  end

  @doc "Lists all savings goals on an account."
  @spec list(String.t(), Client.t() | keyword() | nil) ::
          {:ok, [t()]} | {:error, StarlingBank.Error.t()}
  def list(account_uid, client \\ nil) do
    with {:ok, body} <-
           HTTP.request(
             Client.config(client),
             :get,
             "/api/v2/account/#{account_uid}/savings-goals"
           ) do
      {:ok, Resource.cast_list(body["savingsGoalList"], __MODULE__)}
    end
  end

  @doc "Fetches a single savings goal."
  @spec get(String.t(), String.t(), Client.t() | keyword() | nil) ::
          {:ok, t()} | {:error, StarlingBank.Error.t()}
  def get(account_uid, savings_goal_uid, client \\ nil) do
    path = "/api/v2/account/#{account_uid}/savings-goals/#{savings_goal_uid}"

    with {:ok, body} <- HTTP.request(Client.config(client), :get, path) do
      {:ok, cast(body)}
    end
  end

  @doc """
  Creates a new savings goal.

      StarlingBank.SavingsGoals.create(account_uid, %{
        name: "Holiday",
        currency: "GBP",
        target: %{currency: "GBP", minorUnits: 100_000}
      })
  """
  @spec create(String.t(), map(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def create(account_uid, attrs, client \\ nil) do
    HTTP.request(Client.config(client), :put, "/api/v2/account/#{account_uid}/savings-goals",
      json: attrs
    )
  end

  @doc "Deletes a savings goal."
  @spec delete(String.t(), String.t(), Client.t() | keyword() | nil) ::
          {:ok, nil} | {:error, StarlingBank.Error.t()}
  def delete(account_uid, savings_goal_uid, client \\ nil) do
    HTTP.request(
      Client.config(client),
      :delete,
      "/api/v2/account/#{account_uid}/savings-goals/#{savings_goal_uid}"
    )
  end

  @doc "Adds money to a savings goal (a 'top-up'). `transfer_uid` is an idempotency key you generate."
  @spec add_money(String.t(), String.t(), String.t(), map(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def add_money(account_uid, savings_goal_uid, transfer_uid, attrs, client \\ nil) do
    path =
      "/api/v2/account/#{account_uid}/savings-goals/#{savings_goal_uid}/add-money/#{transfer_uid}"

    HTTP.request(Client.config(client), :put, path, json: attrs)
  end

  @doc "Withdraws money from a savings goal back into the main account."
  @spec withdraw_money(String.t(), String.t(), String.t(), map(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def withdraw_money(account_uid, savings_goal_uid, transfer_uid, attrs, client \\ nil) do
    path =
      "/api/v2/account/#{account_uid}/savings-goals/#{savings_goal_uid}/withdraw-money/#{transfer_uid}"

    HTTP.request(Client.config(client), :put, path, json: attrs)
  end

  @doc "Sets/replaces the photo for a savings goal."
  @spec set_photo(String.t(), String.t(), binary(), Client.t() | keyword() | nil) ::
          {:ok, nil} | {:error, StarlingBank.Error.t()}
  def set_photo(account_uid, savings_goal_uid, image_binary, client \\ nil) do
    path = "/api/v2/account/#{account_uid}/savings-goals/#{savings_goal_uid}/photo"

    HTTP.request(Client.config(client), :put, path,
      json: %{base64EncodedPhoto: Base.encode64(image_binary)}
    )
  end
end
