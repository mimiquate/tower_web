defmodule TowerWeb.MixProject do
  use Mix.Project

  def project do
    [
      app: :tower_web,
      description: "Phoenix LiveView dashboard for browsing Tower error events",
      version: "0.9.1",
      elixir: "~> 1.16",
      start_permanent: Mix.env() == :prod,
      elixirc_paths: elixirc_paths(Mix.env()),
      aliases: aliases(),
      deps: deps(),
      package: package()
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      mod: {TowerWeb.Application, []},
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:tower, "~> 0.7"},
      {:ecto_sql, "~> 3.12"},
      {:postgrex, "~> 0.17"},
      {:uuid_v7, "~> 0.6"},
      {:plug, "~> 1.14"},
      {:phoenix_live_view, "~> 1.1"},
      {:telemetry, "~> 1.1"},
      {:jason, "~> 1.4", optional: true}
    ]
  end

  defp aliases do
    [
      test: ["ecto.create --quiet", "ecto.migrate --quiet", "test"]
    ]
  end

  defp package do
    [
      licenses: ["Apache-2.0"],
      links: %{}
    ]
  end
end
