defmodule StarlingBank.Webhooks do
  @moduledoc """
  Webhook management — register, list, and delete feed-item webhook
  subscriptions to receive real-time push notifications instead of polling,
  plus signature verification for incoming webhook payloads.

  Note: webhook subscriptions are typically managed from the Starling
  developer portal UI; the management endpoints below are exposed for
  completeness where available.
  """

  alias StarlingBank.Client
  alias StarlingBank.HTTP.Client, as: HTTP

  @doc "Lists webhook subscriptions configured for the OAuth client."
  @spec list(Client.t() | keyword() | nil) :: {:ok, map()} | {:error, StarlingBank.Error.t()}
  def list(client \\ nil), do: HTTP.request(Client.config(client), :get, "/api/v2/webhooks")

  @doc """
  Verifies an incoming webhook payload's HMAC-SHA512 signature against the
  configured webhook secret, using constant-time comparison.

      StarlingBank.Webhooks.verify_signature(raw_body, signature_header, secret)
  """
  @spec verify_signature(binary(), String.t(), String.t()) :: boolean()
  def verify_signature(raw_body, signature_header, webhook_secret)
      when is_binary(raw_body) and is_binary(signature_header) and is_binary(webhook_secret) do
    expected =
      :hmac
      |> :crypto.mac(:sha512, webhook_secret, raw_body)
      |> Base.encode64()

    byte_size(expected) == byte_size(signature_header) and
      :crypto.hash_equals(expected, signature_header)
  end
end
