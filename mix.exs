defmodule MiniWeb.MixProject do
  use Mix.Project

  @moduledoc """
  Configuración del proyecto MiniWeb.
  - Define el nombre interno de la app (`app: :mini_web`),
  - la versión de Elixir mínima,
  - dependencias (Plug, Cowboy, Jason),
  - y cuál es el módulo de arranque OTP (MiniWeb.Application).
  """

  def project do
    [
      app: :mini_web,                # Nombre interno de la aplicación
      version: "0.1.0",
      elixir: "~> 1.18",             # 1.18+ (funciona con 1.19.1)
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  @doc """
  Indica a Elixir qué iniciar al ejecutar la app.
  - `mod: {MiniWeb.Application, []}` -> módulo de arranque OTP.
  - `extra_applications: [:logger]`  -> registra el Logger estándar.
  """
  def application do
    [
      mod: {MiniWeb.Application, []},
      extra_applications: [:logger]
    ]
  end

  @doc """
  Dependencias:
  - :plug         -> mini framework HTTP
  - :plug_cowboy  -> servidor HTTP Cowboy integrado con Plug
  - :jason        -> JSON (para futuro mini API)
  """
  defp deps do
    [
      {:plug, "~> 1.15"},
      {:plug_cowboy, "~> 2.7"},
      {:jason, "~> 1.4"}
    ]
  end
end
