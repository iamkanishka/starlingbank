defmodule StarlingBank.Client do
  @moduledoc """
  A reusable, explicit client struct.

  Most functions in `StarlingBank.Resources.*` accept either:

    * a `%StarlingBank.Client{}` built with `new/1`, or
    * a plain keyword list of opts (`access_token:`, `environment:`, ...), or
    * nothing at all, in which case configuration falls back to the
      application environment (see `StarlingBank.Config`).

  Building an explicit client is recommended whenever you talk to multiple
  Starling accounts/environments from the same application (e.g. a
  multi-tenant TPP integration).

  ## Example

      client = StarlingBank.Client.new(access_token: token, environment: :production)
      {:ok, accounts} = StarlingBank.Accounts.list(client)
  """

  alias StarlingBank.Config

  @type t :: %__MODULE__{config: Config.t()}
  defstruct [:config]

  @doc "Builds a new client from opts. See `StarlingBank.Config.new/1`."
  @spec new(keyword()) :: t()
  def new(opts \\ []), do: %__MODULE__{config: Config.new(opts)}

  @doc false
  @spec config(t() | keyword() | nil) :: Config.t()
  def config(%__MODULE__{config: config}), do: config
  def config(opts) when is_list(opts), do: Config.new(opts)
  def config(nil), do: Config.new([])
end
