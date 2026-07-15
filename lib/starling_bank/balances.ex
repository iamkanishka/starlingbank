defmodule StarlingBank.Balances do
  @moduledoc """
  Account balance — cleared, effective, available and pending balances.

  Required scope: `balance:read`.
  """

  alias StarlingBank.Client
  alias StarlingBank.HTTP.Client, as: HTTP

  @type t :: %__MODULE__{
          cleared_balance_minor_units: integer(),
          effective_balance_minor_units: integer(),
          pending_transactions_minor_units: integer(),
          available_to_spend_minor_units: integer(),
          accepted_overdraft_minor_units: integer(),
          amount_due_minor_units: integer(),
          currency: String.t()
        }

  defstruct [
    :cleared_balance_minor_units,
    :effective_balance_minor_units,
    :pending_transactions_minor_units,
    :available_to_spend_minor_units,
    :accepted_overdraft_minor_units,
    :amount_due_minor_units,
    :currency
  ]

  @spec cast(map()) :: t()
  def cast(map) do
    %__MODULE__{
      cleared_balance_minor_units: get_in(map, ["clearedBalance", "minorUnits"]),
      effective_balance_minor_units: get_in(map, ["effectiveBalance", "minorUnits"]),
      pending_transactions_minor_units: get_in(map, ["pendingTransactions", "minorUnits"]),
      available_to_spend_minor_units:
        get_in(map, ["amount", "minorUnits"]) || get_in(map, ["availableToSpend", "minorUnits"]),
      accepted_overdraft_minor_units: get_in(map, ["acceptedOverdraft", "minorUnits"]),
      amount_due_minor_units: get_in(map, ["amountDue", "minorUnits"]),
      currency: get_in(map, ["clearedBalance", "currency"])
    }
  end

  @doc "Fetches the balance for the given account."
  @spec get(String.t(), Client.t() | keyword() | nil) ::
          {:ok, t()} | {:error, StarlingBank.Error.t()}
  def get(account_uid, client \\ nil) do
    with {:ok, body} <-
           HTTP.request(Client.config(client), :get, "/api/v2/accounts/#{account_uid}/balance") do
      {:ok, cast(body)}
    end
  end
end
