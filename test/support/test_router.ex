defmodule TowerWeb.TestRouter do
  @moduledoc false

  use Phoenix.Router

  import TowerWeb.Router

  scope "/admin" do
    tower_dashboard("/tower_errors")
  end
end
