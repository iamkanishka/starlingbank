defmodule StarlingBank.Payees do
  @moduledoc """
  Payees — saved recipients for payments, including their bank account
  details and optional profile images.

  Required scopes: `payee:read`, `payee:create`, `payee:edit`, `payee:delete`,
  `payee-image:read`.
  """

  @behaviour StarlingBank.Resource

  alias StarlingBank.Client
  alias StarlingBank.HTTP.Client, as: HTTP
  alias StarlingBank.Resource

  @type t :: %__MODULE__{
          payee_uid: String.t(),
          payee_name: String.t(),
          phone_number: String.t() | nil,
          payee_type: String.t(),
          first_name: String.t() | nil,
          middle_name: String.t() | nil,
          last_name: String.t() | nil,
          business_name: String.t() | nil,
          date_last_paid: DateTime.t() | nil
        }

  defstruct [
    :payee_uid,
    :payee_name,
    :phone_number,
    :payee_type,
    :first_name,
    :middle_name,
    :last_name,
    :business_name,
    :date_last_paid
  ]

  @impl true
  def cast(map) do
    %__MODULE__{
      payee_uid: map["payeeUid"],
      payee_name: map["payeeName"],
      phone_number: map["phoneNumber"],
      payee_type: map["payeeType"],
      first_name: map["firstName"],
      middle_name: map["middleName"],
      last_name: map["lastName"],
      business_name: map["businessName"],
      date_last_paid: Resource.cast_datetime(map["dateLastPaid"])
    }
  end

  @doc "Lists all saved payees."
  @spec list(Client.t() | keyword() | nil) :: {:ok, [t()]} | {:error, StarlingBank.Error.t()}
  def list(client \\ nil) do
    with {:ok, body} <- HTTP.request(Client.config(client), :get, "/api/v2/payees") do
      {:ok, Resource.cast_list(body["payees"], __MODULE__)}
    end
  end

  @doc "Creates a new payee. `attrs` should match Starling's payee creation schema."
  @spec create(map(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def create(attrs, client \\ nil) do
    HTTP.request(Client.config(client), :put, "/api/v2/payees", json: attrs)
  end

  @doc "Deletes a payee."
  @spec delete(String.t(), Client.t() | keyword() | nil) ::
          {:ok, nil} | {:error, StarlingBank.Error.t()}
  def delete(payee_uid, client \\ nil) do
    HTTP.request(Client.config(client), :delete, "/api/v2/payees/#{payee_uid}")
  end

  @doc "Fetches a payee's profile image as binary image data."
  @spec image(String.t(), Client.t() | keyword() | nil) ::
          {:ok, binary()} | {:error, StarlingBank.Error.t()}
  def image(payee_uid, client \\ nil) do
    HTTP.request(Client.config(client), :get, "/api/v2/payees/#{payee_uid}/image")
  end
end
