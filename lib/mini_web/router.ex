defmodule MiniWeb.Router do
  @moduledoc """
  Router HTTP (Plug) para el CV/portafolio con varias rutas:

    GET "/"          -> Inicio (resumen + navegación)
    GET "/sobre-mi"  -> Perfil, habilidades, links
    GET "/proyectos" -> Listado de proyectos
    GET "/contacto"  -> Email, teléfono, ubicación

  Extras:
  - Sirve /styles.css desde priv/static con Plug.Static.
  - Incluye helpers para responder HTML y escapar texto.
  - Manejo de errores 404 y 500 básicos.
  """

  use Plug.Router           # <- Define init/1 y call/2 (esenciales para Plug)
  use Plug.ErrorHandler

  alias MiniWeb.Data
  import Plug.Conn

  # -------- Middlewares (Plugs) previos a las rutas --------

  # Logger: imprime método/ruta/tiempo en consola
  plug Plug.Logger

  # Archivos estáticos desde /priv/static
  # `from: :mini_web` = nombre de la app (coincide con mix.exs)
  plug Plug.Static,
    at: "/",
    from: :mini_web,
    only: ~w(styles.css)

  # Parsers: permitir formularios y JSON (útil si luego agregas POST/JSON)
  plug Plug.Parsers,
    parsers: [:urlencoded, :json],
    pass: ["*/*"],
    json_decoder: Jason

  # Estas macros activan el enrutado
  plug :match
  plug :dispatch

  # ------------------------ RUTAS HTML ------------------------

  get "/" do
    prof = Data.profile()

    # Cuerpo específico de la página de inicio
    body = """
    <section class="panel">
      <h1>#{escape(prof.nombre)}</h1>
      <p class="role">#{escape(prof.rol)} — #{escape(prof.ubicacion)}</p>
      <p class="summary">#{escape_multiline(prof.resumen)}</p>

      <nav class="nav">
        <a href="/sobre-mi">Sobre mí</a>
        <a href="/proyectos">Proyectos</a>
        <a href="/contacto">Contacto</a>
      </nav>
    </section>
    """

    html(conn, 200, layout("Inicio · CV", body))
  end

  get "/sobre-mi" do
    prof = Data.profile()

    habilidades =
      prof.habilidades
      |> Enum.map(&"<li>#{escape(&1)}</li>")
      |> Enum.join("\n")

    links =
      prof.links
      |> Enum.map(fn %{texto: t, url: u} ->
        ~s|<li><a target="_blank" href="#{escape_attr(u)}">#{escape(t)}</a></li>|
      end)
      |> Enum.join("\n")

    body = """
    <section class="panel">
      <h1>Sobre mí</h1>
      <p class="summary">#{escape_multiline(prof.resumen)}</p>

      <h2>Habilidades</h2>
      <ul class="list">
        #{habilidades}
      </ul>

      <h2>Perfiles</h2>
      <ul class="list">
        #{links}
      </ul>

      <p><a class="back" href="/">← Volver al inicio</a></p>
    </section>
    """

    html(conn, 200, layout("Sobre mí · CV", body))
  end

  get "/proyectos" do
    prof = Data.profile()

    proyectos =
      prof.proyectos
      |> Enum.map(fn %{nombre: n, descripcion: d, url: u} ->
        """
        <article class="card">
          <h3>#{escape(n)}</h3>
          <p>#{escape(d)}</p>
          <p><a target="_blank" href="#{escape_attr(u)}">Ver más</a></p>
        </article>
        """
      end)
      |> Enum.join("\n")

    body = """
    <section class="panel">
      <h1>Proyectos</h1>
      <div class="grid">
        #{proyectos}
      </div>

      <p><a class="back" href="/">← Volver al inicio</a></p>
    </section>
    """

    html(conn, 200, layout("Proyectos · CV", body))
  end

  get "/contacto" do
    prof = Data.profile()

    body = """
    <section class="panel">
      <h1>Contacto</h1>
      <ul class="contact">
        <li><strong>Email:</strong> <a href="mailto:#{escape_attr(prof.email)}">#{escape(prof.email)}</a></li>
        <li><strong>Teléfono:</strong> <a href="tel:#{escape_attr(prof.telefono)}">#{escape(prof.telefono)}</a></li>
        <li><strong>Ubicación:</strong> #{escape(prof.ubicacion)}</li>
      </ul>

      <p><a class="back" href="/">← Volver al inicio</a></p>
    </section>
    """

    html(conn, 200, layout("Contacto · CV", body))
  end

  # 404: cualquier ruta no definida
  match _ do
    html(conn, 404, layout("No encontrado", """
    <section class="panel">
      <h1>404</h1>
      <p>La ruta solicitada no existe.</p>
      <p><a class="back" href="/">← Volver al inicio</a></p>
    </section>
    """))
  end

  # ----------------- Helpers de respuesta/plantilla -----------------

  @doc """
  Envía una respuesta HTML con charset UTF-8.
  """
  defp html(conn, status, body) do
    conn
    |> put_resp_content_type("text/html; charset=utf-8")
    |> send_resp(status, body)
  end

  @doc """
  Layout/base común para todas las páginas (head, header, main, footer).
  """
  defp layout(title, inner_html) do
    """
    <!doctype html>
    <html lang="es">
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>#{escape(title)}</title>
      <link rel="stylesheet" href="/styles.css">
    </head>
    <body>
      <header class="site-header">
        <a class="brand" href="/">MiniWeb</a>
        <nav>
          <a href="/sobre-mi">Sobre mí</a>
          <a href="/proyectos">Proyectos</a>
          <a href="/contacto">Contacto</a>
        </nav>
      </header>

      <main class="container">
        #{inner_html}
      </main>

      <footer class="site-footer">
        <small>Hecho con Elixir + Plug · Demo educativo</small>
      </footer>
    </body>
    </html>
    """
  end

  # ----------------------------- Escapes -----------------------------

  @doc "Escapa texto para HTML (evita inyecciones)."
  defp escape(text) when is_binary(text), do: Plug.HTML.html_escape(text)
  defp escape(_), do: ""

  @doc "Escapa texto para atributos HTML (href, title, etc.)."
  defp escape_attr(text) when is_binary(text), do: Plug.HTML.html_escape(text)
  defp escape_attr(_), do: ""

  @doc "Escapa texto multilínea y convierte saltos de línea a <br>."
  defp escape_multiline(text) when is_binary(text) do
    text |> escape() |> String.replace("\n", "<br>")
  end

  # -------------------------- Error 500 genérico --------------------------

  @impl true
  def handle_errors(conn, _info) do
    html(conn, 500, layout("Error interno", """
    <section class="panel">
      <h1>Error 500</h1>
      <p>Ocurrió un error inesperado en el servidor.</p>
      <p><a class="back" href="/">← Volver al inicio</a></p>
    </section>
    """))
  end
end
