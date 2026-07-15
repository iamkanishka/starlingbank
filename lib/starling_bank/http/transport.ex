defmodule StarlingBank.HTTP.Transport do
  @moduledoc """
  Behaviour for the low-level HTTP transport used by `StarlingBank.HTTP.Client`.

  The default implementation (`StarlingBank.HTTP.Transport.Httpc`) uses
  Erlang's built-in `:httpc`/`:ssl`, so `StarlingBank` has zero required
  runtime HTTP dependencies. Tests inject `StarlingBank.HTTP.Transport.Fake`
  (or any other module implementing this behaviour) via
  `StarlingBank.Config{transport: ...}`.
  """

  @type status :: pos_integer()
  @type headers :: [{String.t(), String.t()}]
  @type body :: binary() | nil

  @callback request(
              method :: atom(),
              url :: String.t(),
              headers :: headers(),
              body :: body(),
              opts :: keyword()
            ) :: {:ok, {status(), headers(), body()}} | {:error, term()}
end
