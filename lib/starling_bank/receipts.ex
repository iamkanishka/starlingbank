defmodule StarlingBank.Receipts do
  @moduledoc """
  Receipts — attach itemized receipts (with optional photo attachments) to
  feed item transactions.

  Required scopes: `receipt:read`, `receipt:write`, `receipts:read`, `attachment:read`.
  """

  alias StarlingBank.Client
  alias StarlingBank.HTTP.Client, as: HTTP

  @doc "Creates a standalone receipt (not yet attached to a transaction)."
  @spec create(map(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def create(attrs, client \\ nil) do
    HTTP.request(Client.config(client), :post, "/api/v2/feed/receipt", json: attrs)
  end

  @doc "Fetches a receipt by UID."
  @spec get(String.t(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def get(receipt_uid, client \\ nil) do
    HTTP.request(Client.config(client), :get, "/api/v2/feed/receipt/#{receipt_uid}")
  end

  @doc "Attaches an existing (or new) receipt to a specific feed item / transaction."
  @spec attach_to_transaction(String.t(), map(), Client.t() | keyword() | nil) ::
          {:ok, nil} | {:error, StarlingBank.Error.t()}
  def attach_to_transaction(feed_item_uid, attrs, client \\ nil) do
    HTTP.request(Client.config(client), :put, "/api/v2/feed/receipt/#{feed_item_uid}",
      json: attrs
    )
  end

  @doc "Lists receipts attached to a given feed item."
  @spec list_for_transaction(String.t(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def list_for_transaction(feed_item_uid, client \\ nil) do
    HTTP.request(Client.config(client), :get, "/api/v2/feed/receipt/#{feed_item_uid}/receipts")
  end

  @doc "Uploads a binary attachment (e.g. photo of a receipt) and returns its attachment UID."
  @spec upload_attachment(String.t(), binary(), String.t(), Client.t() | keyword() | nil) ::
          {:ok, map()} | {:error, StarlingBank.Error.t()}
  def upload_attachment(receipt_uid, binary, content_type, client \\ nil) do
    path = "/api/v2/feed/receipt/#{receipt_uid}/attachment"

    HTTP.request(Client.config(client), :post, path,
      json: %{contentType: content_type, base64EncodedPhoto: Base.encode64(binary)}
    )
  end

  @doc "Downloads a receipt attachment's binary content by UID."
  @spec get_attachment(String.t(), String.t(), Client.t() | keyword() | nil) ::
          {:ok, binary()} | {:error, StarlingBank.Error.t()}
  def get_attachment(receipt_uid, attachment_uid, client \\ nil) do
    path = "/api/v2/feed/receipt/#{receipt_uid}/attachment/#{attachment_uid}"
    HTTP.request(Client.config(client), :get, path)
  end
end
