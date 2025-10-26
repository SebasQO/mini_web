defmodule MiniWeb.Data do
  @moduledoc """
  Datos centralizados del CV/portafolio.
  Ventajas:
  - Evita 'quemar' texto en el Router.
  - Permite modificar el CV desde un solo lugar.
  """

  @doc """
  Perfil del programador. Personaliza estos datos como quieras.
  """
  def profile do
    %{
      nombre: "Programador Nombre",
      rol: "Desarrollador Web/Móvil",
      ubicacion: "San José, Costa Rica",
      email: "programador@example.com",
      telefono: "+506 8888-0000",
      resumen: """
      Desarrollador con interés en back-end (Elixir, Node), front-end (React)
      y sistemas en tiempo real. Me enfoco en código limpio, pruebas y DX.
      """,
      habilidades: [
        "Elixir / Phoenix",
        "JavaScript / TypeScript / React",
        "Node.js / Express",
        "PostgreSQL / Redis",
        "HTML / CSS / Tailwind",
        "Git / CI / Docker básico"
      ],
      proyectos: [
        %{
          nombre: "Tetrex",
          descripcion: "Juego tipo Tetris con Phoenix LiveView.",
          url: "https://github.com/mjftw/Tetrex"
        },
        %{
          nombre: "CryptoX",
          descripcion: "Plataforma educativa de ciberseguridad (multi-juegos).",
          url: "#"
        },
        %{
          nombre: "BiblioPoás",
          descripcion: "Sistema de biblioteca en PHP/MySQL (roles, CRUD).",
          url: "#"
        }
      ],
      links: [
        %{texto: "GitHub", url: "https://github.com/tu-usuario"},
        %{texto: "LinkedIn", url: "https://www.linkedin.com/in/tu-perfil/"}
      ]
    }
  end
end
