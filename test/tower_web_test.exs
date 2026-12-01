defmodule MyAppWeb.Router do
  use Phoenix.Router

  import TowerWeb.Router

  scope "/admin" do
    tower_dashboard("/tower_errors")
  end
end

defmodule MyAppWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :tower_web
end

defmodule TowerWebTest do
  use ExUnit.Case

  @id "01a13157-7d12-7849-addc-60108c5ba540"

  defmodule RouterWithoutDashboard do
    use Phoenix.Router
  end

  defmodule PrefixedEndpoint do
    use Phoenix.Endpoint, otp_app: :tower_web
  end

  setup_all do
    Application.put_env(:tower_web, MyAppWeb.Endpoint,
      url: [scheme: "https", host: "example.com", port: 443]
    )

    Application.put_env(:tower_web, PrefixedEndpoint,
      url: [scheme: "https", host: "example.com", port: 443, path: "/app"]
    )

    start_supervised!(MyAppWeb.Endpoint)
    start_supervised!(PrefixedEndpoint)

    :ok
  end

  describe "occurrence_url/1" do
    test "infers the endpoint and router from otp_app" do
      put_env(:tower_web, :otp_app, :my_app)

      assert TowerWeb.occurrence_url(@id) ==
               "https://example.com/admin/tower_errors/occurrences/#{@id}"
    end

    test "uses the configured endpoint and router over the inferred ones" do
      put_env(:tower_web, :otp_app, :other_app)
      put_env(:tower_web, :endpoint, PrefixedEndpoint)
      put_env(:tower_web, :router, MyAppWeb.Router)

      assert TowerWeb.occurrence_url(@id) ==
               "https://example.com/app/admin/tower_errors/occurrences/#{@id}"
    end

    test "returns nil when the inferred modules don't exist" do
      put_env(:tower_web, :otp_app, :other_app)

      assert TowerWeb.occurrence_url(@id) == nil
    end

    test "returns nil when the router doesn't mount the dashboard" do
      put_env(:tower_web, :otp_app, :my_app)
      put_env(:tower_web, :router, RouterWithoutDashboard)

      assert TowerWeb.occurrence_url(@id) == nil
    end
  end

  defp put_env(app, key, value) do
    original_value = Application.get_env(app, key)
    Application.put_env(app, key, value)

    on_exit(fn ->
      if original_value == nil do
        Application.delete_env(app, key)
      else
        Application.put_env(app, key, original_value)
      end
    end)
  end
end
