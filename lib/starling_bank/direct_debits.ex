defmodule StarlingBank.DirectDebits do
  @moduledoc """
  Direct Debit mandates — list and cancel Direct Debit instructions set up
  against an account.

  Required scopes: `mandate:read`, `mandate:delete`.
  """

  @behaviour StarlingBank.Resource

  alias StarlingBank.Client
  alias StarlingBank.HTTP.Client, as: HTTP
  alias StarlingBank.Resource

  @type t :: %__MODULE__{
          mandate_uid: String.t(),
          reference: String.t() | nil,
          status: String.t(),
          source: String.t() | nil,
          created: DateTime.t() | nil,
          originator_name: String.t() | nil
        }

  defstruct [:mandate_uid, :reference, :status, :source, :created, :originator_name]

  @impl true
  def cast(map) do
    %__MODULE__{
      mandate_uid: map["uid"] || map["mandateUid"],
      reference: map["reference"],
      status: map["status"],
      source: map["source"],
      created: Resource.cast_datetime(map["created"]),
      originator_name: map["originatorName"]
    }
  end

  @doc "Lists all Direct Debit mandates on the default/given account."
  @spec list(Client.t() | keyword() | nil) :: {:ok, [t()]} | {:error, StarlingBank.Error.t()}
  def list(client \\ nil) do
    with {:ok, body} <- HTTP.request(Client.config(client), :get, "/api/v2/direct-debit/mandates") do
      {:ok, Resource.cast_list(body["mandates"], __MODULE__)}
    end
  end

  @doc "Fetches a single mandate by UID."
  @spec get(String.t(), Client.t() | keyword() | nil) ::
          {:ok, t()} | {:error, StarlingBank.Error.t()}
  def get(mandate_uid, client \\ nil) do
    with {:ok, body} <-
           HTTP.request(
             Client.config(client),
             :get,
             "/api/v2/direct-debit/mandates/#{mandate_uid}"
           ) do
      {:ok, cast(body)}
    end
  end

  @doc "Cancels a Direct Debit mandate."
  @spec delete(String.t(), Client.t() | keyword() | nil) ::
          {:ok, nil} | {:error, StarlingBank.Error.t()}
  def delete(mandate_uid, client \\ nil) do
    HTTP.request(Client.config(client), :delete, "/api/v2/direct-debit/mandates/#{mandate_uid}")
  end
end
