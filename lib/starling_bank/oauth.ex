defmodule StarlingBank.OAuth do
  @moduledoc """
  OAuth2 authorization code flow helpers — exchanging an authorization code
  for an access/refresh token, and refreshing an expired access token.

  Starling's OAuth token endpoint lives on the API host, so this reuses the
  same zero-dependency transport as the rest of the client, but posts
  `application/x-www-form-urlencoded` per the OAuth2 spec instead of JSON.

  ## Authorization URL

  Direct the account holder to the URL built by `authorize_url/1`:

      https://oauth.starlingbank.com/?client_id=...&redirect_uri=...&response_type=code&scope=...

  (sandbox: `https://oauth-sandbox.starlingbank.com/`)
  """

  alias StarlingBank.Error

  @production_token_url "https://api.starlingbank.com/oauth/access-token"
  @sandbox_token_url "https://api-sandbox.starlingbank.com/oauth/access-token"

  @doc """
  Exchanges an authorization `code` for an access token + refresh token.

      StarlingBank.OAuth.exchange_code(
        code: code,
        client_id: client_id,
        client_secret: client_secret,
        redirect_uri: redirect_uri,
        environment: :production
      )
  """
  @spec exchange_code(keyword()) :: {:ok, map()} | {:error, Error.t()}
  def exchange_code(opts) do
    post_token(
      token_url(opts),
      transport(opts),
      grant_type: "authorization_code",
      code: Keyword.fetch!(opts, :code),
      client_id: Keyword.fetch!(opts, :client_id),
      client_secret: Keyword.fetch!(opts, :client_secret),
      redirect_uri: Keyword.fetch!(opts, :redirect_uri)
    )
  end

  @doc "Exchanges a refresh token for a new access token (and rotated refresh token)."
  @spec refresh_token(keyword()) :: {:ok, map()} | {:error, Error.t()}
  def refresh_token(opts) do
    post_token(
      token_url(opts),
      transport(opts),
      grant_type: "refresh_token",
      refresh_token: Keyword.fetch!(opts, :refresh_token),
      client_id: Keyword.fetch!(opts, :client_id),
      client_secret: Keyword.fetch!(opts, :client_secret)
    )
  end

  @doc "Builds the authorization-page URL the account holder should be redirected to."
  @spec authorize_url(keyword()) :: String.t()
  def authorize_url(opts) do
    base =
      case Keyword.get(opts, :environment, :sandbox) do
        :production -> "https://oauth.starlingbank.com/"
        :sandbox -> "https://oauth-sandbox.starlingbank.com/"
      end

    query =
      [
        client_id: Keyword.fetch!(opts, :client_id),
        redirect_uri: Keyword.fetch!(opts, :redirect_uri),
        response_type: "code",
        scope: Keyword.get(opts, :scope)
      ]
      |> Enum.reject(fn {_, v} -> is_nil(v) end)
      |> URI.encode_query()

    base <> "?" <> query
  end

  defp token_url(opts) do
    case Keyword.get(opts, :environment, :sandbox) do
      :production -> @production_token_url
      :sandbox -> @sandbox_token_url
    end
  end

  defp transport(opts), do: Keyword.get(opts, :transport, StarlingBank.HTTP.Transport.Httpc)

  defp post_token(url, transport, form) do
    body = URI.encode_query(form)

    headers = [
      {"content-type", "application/x-www-form-urlencoded"},
      {"accept", "application/json"}
    ]

    case transport.request(:post, url, headers, body, []) do
      {:ok, {status, _headers, resp_body}} when status in 200..299 ->
        {:ok, Jason.decode!(resp_body)}

      {:ok, {status, _headers, resp_body}} ->
        {:error, Error.from_response(status, decode(resp_body))}

      {:error, reason} ->
        {:error, Error.network_error(reason)}
    end
  end

  defp decode(body) do
    case Jason.decode(body) do
      {:ok, decoded} -> decoded
      {:error, _} -> %{"raw" => body}
    end
  end
end
