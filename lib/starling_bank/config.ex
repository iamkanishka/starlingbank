defmodule StarlingBank.Config do
  @moduledoc """
  Runtime configuration resolution for `StarlingBank`.

  Configuration can be supplied in three ways, resolved in this order of
  precedence (highest first):

    1. Options passed directly to a client call (`opts[:access_token]`, etc.)
    2. A named client struct built with `StarlingBank.Client.new/1`
    3. Application environment:

       config :starling_bank,
         access_token: {:system, "STARLING_ACCESS_TOKEN"},
         environment: :sandbox,
         receive_timeout: 15_000,
         retry: [max_attempts: 3, base_delay_ms: 250]
  """

  @type environment :: :production | :sandbox

  @production_url "https://api.starlingbank.com"
  @sandbox_url "https://api-sandbox.starlingbank.com"

  @type t :: %__MODULE__{
          access_token: String.t() | nil,
          environment: environment(),
          base_url: String.t(),
          receive_timeout: pos_integer(),
          connect_timeout: pos_integer(),
          retry: keyword(),
          user_agent: String.t(),
          transport: module()
        }

  defstruct access_token: nil,
            environment: :sandbox,
            base_url: nil,
            receive_timeout: 15_000,
            connect_timeout: 5_000,
            retry: [max_attempts: 3, base_delay_ms: 250, max_delay_ms: 4_000],
            user_agent: "starling_bank-elixir/1.0.0",
            transport: StarlingBank.HTTP.Transport.Httpc

  @doc """
  Builds a `StarlingBank.Config` struct, resolving values from the given
  opts, falling back to application environment.
  """
  @spec new(keyword()) :: t()
  def new(opts \\ []) do
    env = resolve(opts, :environment, :sandbox)

    %__MODULE__{
      access_token: resolve(opts, :access_token, nil) |> resolve_value(),
      environment: env,
      base_url: opts[:base_url] || base_url_for(env),
      receive_timeout: resolve(opts, :receive_timeout, 15_000),
      connect_timeout: resolve(opts, :connect_timeout, 5_000),
      retry: resolve(opts, :retry, max_attempts: 3, base_delay_ms: 250, max_delay_ms: 4_000),
      user_agent: resolve(opts, :user_agent, "starling_bank-elixir/1.0.0"),
      transport: resolve(opts, :transport, StarlingBank.HTTP.Transport.Httpc)
    }
  end

  @spec base_url_for(environment()) :: String.t()
  def base_url_for(:production), do: @production_url
  def base_url_for(:sandbox), do: @sandbox_url

  defp resolve(opts, key, default) do
    Keyword.get(opts, key, Application.get_env(:starling_bank, key, default))
  end

  defp resolve_value({:system, var}), do: System.get_env(var)
  defp resolve_value({:system, var, default}), do: System.get_env(var, default)
  defp resolve_value(value), do: value
end
