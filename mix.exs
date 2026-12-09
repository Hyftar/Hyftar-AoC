defmodule HyftarAoc.MixProject do
  use Mix.Project

  def project do
    [
      app: :hyftar_aoc,
      version: "0.1.0",
      elixir: "~> 1.20",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      mod: {HyftarAoc.Application, []},
      extra_applications: [:logger, :memoize]
    ]
  end

  def cli do
    [preferred_envs: ["aoc.test": :test]]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:aoc, "~> 0.17"},
      {:memoize, "~> 1.4"},
      {:math, "~> 0.7.0"}
      # {:dep_from_hexpm, "~> 0.3.0"},
      # {:dep_from_git, git: "https://github.com/elixir-lang/my_dep.git", tag: "0.1.0"}
    ]
  end
end
