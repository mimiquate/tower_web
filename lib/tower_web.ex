defmodule TowerWeb do
  @moduledoc """
  TowerWeb provides a dashboard UI for viewing Tower events stored in TowerDB.

  Mount in your Phoenix router:

      use TowerWeb.Web, :router

      scope "/" do
        pipe_through :browser
        tower_dashboard "/tower"
      end
  """

  defmacro __using__(which) do
    quote do
      use TowerWeb.Web, unquote(which)
    end
  end

  @doc """
  Returns the absolute URL of the occurrence with the given id in the dashboard.

  The URL is built from the host application's endpoint (scheme, host, port
  and `url[:path]`) and the path where `tower_dashboard/2` is mounted in its
  router.

  Both are inferred from `otp_app` following Phoenix conventions: for
  `otp_app: :my_app` they are `MyAppWeb.Endpoint` and `MyAppWeb.Router`.
  They can be overridden when the application doesn't follow that convention:

      config :tower_web,
        endpoint: MyAppWeb.Endpoint,
        router: MyAppWeb.Router

  Returns `nil` when the endpoint or router can't be found, or the router
  doesn't mount `tower_dashboard/2`.
  """
  def occurrence_url(id) do
    endpoint = host_module(:endpoint, "Endpoint")
    router = host_module(:router, "Router")

    if exports?(endpoint, :url, 0) and exports?(router, :__tower_dashboard_path__, 0) do
      endpoint.url() <> endpoint.path("#{router.__tower_dashboard_path__()}/occurrences/#{id}")
    end
  end

  defp host_module(key, suffix) do
    case Application.fetch_env(:tower_web, key) do
      {:ok, module} ->
        module

      :error ->
        case Application.fetch_env(:tower_web, :otp_app) do
          {:ok, otp_app} -> Module.concat([Macro.camelize("#{otp_app}") <> "Web", suffix])
          :error -> nil
        end
    end
  end

  defp exports?(module, fun, arity) do
    Code.ensure_loaded?(module) and function_exported?(module, fun, arity)
  end
end
