defmodule TowerWeb.Live.Settings.IndexTest do
  use TowerWeb.DB.DataCase

  import Phoenix.LiveViewTest

  alias TowerWeb.DB.Settings
  alias TowerWeb.Live.Settings.Index

  defp socket do
    %Phoenix.LiveView.Socket{assigns: %{flash: %{}, __changed__: %{}}}
  end

  describe "render/1" do
    test "shows the filtered params input with its value" do
      html =
        render_component(&Index.render/1, %{
          base_path: "/tower",
          filtered_params: "ssn, token",
          flash: %{}
        })

      assert html =~ "Filtered params"
      assert html =~ ~s(value="ssn, token")
      assert html =~ "Save"
    end
  end

  describe "mount/3" do
    test "shows the defaults when nothing was saved" do
      {:ok, socket} = Index.mount(%{}, %{"base_path" => "/tower"}, socket())

      assert socket.assigns.filtered_params ==
               "password, password_confirmation, token, secret, api_key, authorization, credit_card, cvv"
    end

    test "shows the saved keys" do
      assert {:ok, ["ssn", "token"]} = Settings.update_filtered_param_keys("ssn, token")

      {:ok, socket} = Index.mount(%{}, %{"base_path" => "/tower"}, socket())

      assert socket.assigns.filtered_params == "ssn, token"
    end
  end

  describe "handle_event save" do
    test "saves normalized keys and shows them in the input" do
      {:noreply, socket} =
        Index.handle_event("save", %{"filtered_params" => " SSN, token,, ssn "}, socket())

      assert socket.assigns.filtered_params == "ssn, token"
      assert socket.assigns.flash["info"] == "Settings saved"
      assert Settings.filtered_param_keys() == ["ssn", "token"]
    end

    test "keeps the typed input and shows the validation error" do
      {:noreply, socket} =
        Index.handle_event("save", %{"filtered_params" => "phone number"}, socket())

      assert socket.assigns.filtered_params == "phone number"
      assert socket.assigns.flash["error"] == "Invalid params format"
    end
  end
end
