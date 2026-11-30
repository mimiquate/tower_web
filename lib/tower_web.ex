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

  require Logger

  @key {__MODULE__, :dashboard}

  defmacro __using__(which) do
    quote do
      use TowerWeb.Web, unquote(which)
    end
  end

  @doc """
  Returns the absolute URL of the occurrence with the given id in the dashboard.

  Needs no configuration: the host endpoint is captured when it starts and the
  path comes from `tower_dashboard/2` in the router of the same application.

  Returns `nil` when the endpoint has not started, the dashboard is not mounted,
  or more than one endpoint in the application mounts it.
  """
  def occurrence_url(id) do
    :application.get_application(self()) |> IO.inspect()

    case :persistent_term.get(@key, nil) do
      {endpoint, path} -> endpoint.url() <> endpoint.path("#{path}/occurrences/#{id}")
      _ -> nil
    end
  end

  @doc false
  def handle_endpoint_init(_event, _measurements, %{module: endpoint, otp_app: otp_app}, _config) do
    with [path] <- dashboard_paths(otp_app) do
      case :persistent_term.get(@key, nil) do
        nil ->
          :persistent_term.put(@key, {endpoint, path})

        {^endpoint, ^path} ->
          :ok

        _ ->
          Logger.warning(
            "TowerWeb: more than one endpoint in #{otp_app}, occurrence links disabled"
          )

          :persistent_term.put(@key, :ambiguous)
      end
    end
  end

  defp dashboard_paths(otp_app) do
    for mod <- Application.spec(otp_app, :modules),
        Code.ensure_loaded?(mod),
        function_exported?(mod, :__tower_web_dashboard_path__, 0),
        do: mod.__tower_web_dashboard_path__()
  end
end
