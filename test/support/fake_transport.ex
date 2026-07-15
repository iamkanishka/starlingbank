defmodule StarlingBank.Test.FakeTransport do
  @moduledoc """
  Test double for `StarlingBank.HTTP.Transport`. Responses are registered per
  test process via the process dictionary, keyed by `{method, path}`
  (path only — host/scheme are ignored so tests don't need a real base URL).
  """

  @behaviour StarlingBank.HTTP.Transport

  @doc "Registers a canned `{status, headers, body}` response for the given method + path, for the calling test process."
  @spec stub(atom(), String.t(), pos_integer(), list(), binary() | nil) :: :ok
  def stub(method, path, status, headers \\ [], body \\ nil) do
    Process.put({__MODULE__, method, path}, {status, headers, body})
    :ok
  end

  @impl true
  def request(method, url, _headers, _body, _opts) do
    path = URI.parse(url).path

    case Process.get({__MODULE__, method, path}) do
      nil -> {:error, :not_stubbed}
      response -> {:ok, response}
    end
  end
end
