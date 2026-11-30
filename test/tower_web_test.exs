defmodule TowerWebTest do
  use ExUnit.Case

  import ExUnit.CaptureIO
  import ExUnit.CaptureLog

  @id "01a13157-7d12-7849-addc-60108c5ba540"
  @event [:phoenix, :endpoint, :init]

  defmodule Endpoint do
    def url, do: "http://localhost:4000"
    def path(path), do: path
  end

  defmodule OtherEndpoint do
    def url, do: "http://localhost:4001"
    def path(path), do: path
  end

  setup do
    on_exit(fn -> :persistent_term.erase({TowerWeb, :dashboard}) end)
  end

  describe "occurrence_url/1" do
    test "builds the URL from the started endpoint and the mounted dashboard" do
      :telemetry.execute(@event, %{}, %{module: Endpoint, otp_app: :tower_web})

      assert TowerWeb.occurrence_url(@id) ==
               "http://localhost:4000/admin/tower_errors/occurrences/#{@id}"
    end

    test "returns nil when no endpoint has started" do
      assert TowerWeb.occurrence_url(@id) == nil
    end

    test "returns nil when the endpoint's application doesn't mount the dashboard" do
      :telemetry.execute(@event, %{}, %{module: Endpoint, otp_app: :tower})

      assert TowerWeb.occurrence_url(@id) == nil
    end

    test "keeps the URL when the same endpoint restarts" do
      :telemetry.execute(@event, %{}, %{module: Endpoint, otp_app: :tower_web})
      :telemetry.execute(@event, %{}, %{module: Endpoint, otp_app: :tower_web})

      assert TowerWeb.occurrence_url(@id) ==
               "http://localhost:4000/admin/tower_errors/occurrences/#{@id}"
    end

    test "returns nil and warns when two endpoints of the application start" do
      :telemetry.execute(@event, %{}, %{module: Endpoint, otp_app: :tower_web})

      assert capture_log(fn ->
               :telemetry.execute(@event, %{}, %{module: OtherEndpoint, otp_app: :tower_web})
             end) =~ "more than one endpoint in tower_web"

      assert TowerWeb.occurrence_url(@id) == nil
    end
  end

  describe "tower_dashboard/2" do
    test "warns at compile time and keeps the first path when mounted twice" do
      {{:module, router, _, _}, warning} =
        with_io(:stderr, fn ->
          defmodule TwiceMountedRouter do
            use Phoenix.Router
            import TowerWeb.Router

            tower_dashboard("/first")
            tower_dashboard("/second", as: :second_dashboard)
          end
        end)

      assert warning =~ "tower_dashboard mounted more than once"
      assert router.__tower_web_dashboard_path__() == "/first"
    end
  end
end
