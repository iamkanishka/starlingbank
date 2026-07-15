defmodule StarlingBank.Payments do
  @moduledoc """
  Outbound payments — one-off local (Faster Payments) payments, international
  payments, and management of standing orders.

  Required scopes: `pay-local:read`, `pay-local:create`, `pay-local-once:create`,
  `pay-foreign:create`, `standing-order:read`, `standing-order:create`,
  `standing-order:delete`.
  """

  alias StarlingBank.Client
  alias StarlingBank.HTTP.Client, as: HTTP

  @doc """
  Makes a single, immediate local (domestic, GBP, Faster Payments) payment
  from an account to an existing payee.

      StarlingBank.Payments.pay_local_once(account_uid, category_uid, %{
        amount: %{currency: "GBP", minorUnits: 1_000},
        reference: "Invoice 123",
        payeeUid: payee_uid,
        payeeAccountUid: payee_account_uid
      })
  """
  @spec pay_local_once(String.t(), String.t(), map(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def pay_local_once(account_uid, category_uid, attrs, client \\ nil) do
    path = "/api/v2/payments/local/account/#{account_uid}/category/#{category_uid}"
    HTTP.request(Client.config(client), :put, path, json: attrs)
  end

  @doc "Initiates an international payment to an overseas payee."
  @spec pay_international(String.t(), String.t(), map(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def pay_international(account_uid, category_uid, attrs, client \\ nil) do
    path = "/api/v2/payments/international/account/#{account_uid}/category/#{category_uid}"
    HTTP.request(Client.config(client), :post, path, json: attrs)
  end

  @doc "Gets a currency-converted quote for an international payment before submitting it."
  @spec international_quote(String.t(), map(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def international_quote(account_uid, attrs, client \\ nil) do
    HTTP.request(
      Client.config(client),
      :post,
      "/api/v2/payments/international/account/#{account_uid}/quote",
      json: attrs
    )
  end

  @doc "Lists upcoming/local payments scheduled or made from an account."
  @spec list_local(String.t(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def list_local(account_uid, client \\ nil) do
    HTTP.request(Client.config(client), :get, "/api/v2/payments/local/account/#{account_uid}")
  end

  @doc """
  Creates a recurring local payment instruction (distinct from a one-off
  `pay_local_once/4` and from a `put_standing_order/5` — used for
  Starling's `pay-local:create` recurring payment scope where supported).
  """
  @spec create_local_payment(String.t(), String.t(), map(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def create_local_payment(account_uid, category_uid, attrs, client \\ nil) do
    path = "/api/v2/payments/local/account/#{account_uid}/category/#{category_uid}/recurring"
    HTTP.request(Client.config(client), :put, path, json: attrs)
  end

  ## Standing Orders

  @doc "Lists standing orders for an account/category."
  @spec list_standing_orders(String.t(), String.t(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def list_standing_orders(account_uid, category_uid, client \\ nil) do
    path =
      "/api/v2/payments/local/account/#{account_uid}/category/#{category_uid}/standing-orders"

    HTTP.request(Client.config(client), :get, path)
  end

  @doc "Creates or replaces a standing order."
  @spec put_standing_order(
          String.t(),
          String.t(),
          String.t(),
          map(),
          Client.t() | keyword() | nil
        ) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def put_standing_order(account_uid, category_uid, payment_order_uid, attrs, client \\ nil) do
    path =
      "/api/v2/payments/local/account/#{account_uid}/category/#{category_uid}/standing-orders/#{payment_order_uid}"

    HTTP.request(Client.config(client), :put, path, json: attrs)
  end

  @doc "Cancels (deletes) a standing order."
  @spec delete_standing_order(String.t(), String.t(), String.t(), Client.t() | keyword() | nil) ::
          {:ok, nil} | {:error, StarlingBank.Error.t()}
  def delete_standing_order(account_uid, category_uid, payment_order_uid, client \\ nil) do
    path =
      "/api/v2/payments/local/account/#{account_uid}/category/#{category_uid}/standing-orders/#{payment_order_uid}"

    HTTP.request(Client.config(client), :delete, path)
  end
end
