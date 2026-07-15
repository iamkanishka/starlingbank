defmodule StarlingBank.HTTP.Transport.Httpc do
  @moduledoc """
  Default `StarlingBank.HTTP.Transport` implementation, built entirely on
  Erlang/OTP's `:httpc` and `:ssl` (`:inets`, `:ssl`, `:public_key`) — no
  third-party HTTP client dependency required.
  """

  @behaviour StarlingBank.HTTP.Transport

  @impl true
  def request(method, url, headers, body, opts) do
    url = String.to_charlist(url)

    erl_headers =
      Enum.map(headers, fn {k, v} -> {String.to_charlist(k), String.to_charlist(v)} end)

    http_opts = [
      timeout: Keyword.get(opts, :receive_timeout, 15_000),
      connect_timeout: Keyword.get(opts, :connect_timeout, 5_000),
      ssl: [
        verify: :verify_peer,
        cacerts: :public_key.cacerts_get(),
        depth: 4,
        customize_hostname_check: [match_fun: :public_key.pkix_verify_hostname_match_fun(:https)]
      ]
    ]

    request =
      case {method, body} do
        {:get, _} -> {url, erl_headers}
        {:delete, nil} -> {url, erl_headers}
        {_, nil} -> {url, erl_headers ++ [{~c"content-length", ~c"0"}], ~c"application/json", []}
        {_, body} -> {url, erl_headers, ~c"application/json", body}
      end

    case :httpc.request(method, request, http_opts, body_format: :binary) do
      {:ok, {{_proto, status, _reason}, resp_headers, resp_body}} ->
        headers = Enum.map(resp_headers, fn {k, v} -> {to_string(k), to_string(v)} end)
        {:ok, {status, headers, resp_body}}

      {:error, reason} ->
        {:error, reason}
    end
  end
end
