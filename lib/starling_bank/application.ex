defmodule StarlingBank.Application do
  @moduledoc false
  use Application

  @impl true
  def start(_type, _args) do
    :inets.start()
    _ = Application.ensure_all_started(:ssl)

    children = []
    opts = [strategy: :one_for_one, name: StarlingBank.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
