defmodule StarlingBank.MixProject do
  use Mix.Project

  @version "1.0.0"
  @source_url "https://github.com/iamkanishka/starling_bank"

  def project do
    [
      app: :starling_bank,
      version: @version,
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      elixirc_paths: elixirc_paths(Mix.env()),
      name: "StarlingBank",
      description: description(),
      package: package(),
      source_url: @source_url,
      docs: docs(),
      dialyzer: [
        plt_add_apps: [:mix, :ex_unit, :inets, :ssl, :public_key, :crypto],
        plt_core_path: "priv/plts",
        plt_local_path: "priv/plts",
        flags: [:error_handling, :underspecs]
      ]
    ]
  end

  def application do
    [
      extra_applications: [:logger, :crypto, :inets, :ssl, :public_key],
      mod: {StarlingBank.Application, []}
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:jason, "~> 1.4.4", override: true},
      {:telemetry, "~> 1.2"},
      {:credo, "~> 1.7.7", only: [:dev, :test], runtime: false},
      {:bunt, "~> 1.0", only: [:dev, :test], runtime: false, override: true},
      {:file_system, "~> 1.0", only: [:dev, :test], runtime: false, override: true},
      {:dialyxir, "~> 1.4.3", only: [:dev, :test], runtime: false},
      {:erlex, "~> 0.2.6", only: [:dev, :test], runtime: false, override: true},
      {:ex_doc, "~> 0.38", only: :dev, runtime: false}
    ]
  end

  defp description do
    "A complete, production-grade Elixir client for the Starling Bank Public API " <>
      "(Accounts, Payments, Savings Goals, Direct Debits, Cards, Webhooks, and more)."
  end

  defp package do
    [
      name: "starling_bank",
      maintainers: ["Kanishka Naik"],
      licenses: ["MIT"],
      links: %{
        "GitHub" => @source_url,
        "Starling API Docs" => "https://developer.starlingbank.com/docs"
      },
      files: ~w(lib mix.exs README.md CHANGELOG.md LICENSE .formatter.exs)
    ]
  end

  defp docs do
    [
      main: "readme",
      source_ref: "v#{@version}",
      extras: ["README.md", "CHANGELOG.md", "LICENSE"],
      groups_for_modules: [
        HTTP: ~r/StarlingBank\.HTTP\./,
        Errors: ~r/StarlingBank\.Error/
      ]
    ]
  end
end
