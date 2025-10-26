defmodule MiniWeb.Application do
  @moduledoc """
  Punto de arranque (OTP Application) del proyecto MiniWeb.

  - Inicia el servidor HTTP Cowboy usando Plug.Cowboy.
  - Monta el Router (MiniWeb.Router) para despachar las rutas.
  - Puerto configurable con la variable de entorno PORT (default 4000).
  - Supervisor `:one_for_one`: si un hijo falla, solo ese se reinicia.
  """

  use Application

  @impl true
  def start(_type, _args) do
    # Permite ejecutar en otro puerto, ej: PORT=4001 mix run --no-halt
    port = String.to_integer(System.get_env("PORT") || "4000")

    children = [
      # Inicia Cowboy + Plug con nuestro Router:
      # - scheme: :http (también podría ser :https si configuras TLS)
      # - plug:   MiniWeb.Router (módulo que define las rutas)
      # - options: puerto y otras opciones
      {Plug.Cowboy, scheme: :http, plug: MiniWeb.Router, options: [port: port]}
    ]

    opts = [strategy: :one_for_one, name: MiniWeb.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
