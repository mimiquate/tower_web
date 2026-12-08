defmodule TowerWeb.DB.SettingsTest do
  use TowerWeb.DB.DataCase

  alias TowerWeb.DB.Repo
  alias TowerWeb.DB.Setting
  alias TowerWeb.DB.Settings

  @default_keys ~w(
    password password_confirmation token secret api_key
    authorization credit_card cvv
  )

  describe "filtered_param_keys/0" do
    test "returns the defaults when nothing was saved" do
      assert Settings.filtered_param_keys() == @default_keys
    end

    test "returns the defaults when the row exists without the section" do
      Repo.repo().insert!(%Setting{id: 1})

      assert Settings.filtered_param_keys() == @default_keys
    end
  end

  describe "update_filtered_param_keys/1" do
    test "normalizes and persists the keys" do
      assert {:ok, ["ssn", "phone_number"]} =
               Settings.update_filtered_param_keys(" SSN, phone_number,, ssn ")

      assert Settings.filtered_param_keys() == ["ssn", "phone_number"]

      assert {:ok, ["token"]} = Settings.update_filtered_param_keys("token")
      assert Settings.filtered_param_keys() == ["token"]
    end

    test "saves an empty list, which disables filtering" do
      assert {:ok, []} = Settings.update_filtered_param_keys(" , ")
      assert Settings.filtered_param_keys() == []
    end

    test "rejects invalid keys without saving" do
      assert {:error, %Ecto.Changeset{}} =
               Settings.update_filtered_param_keys("ssn, phone number")

      assert Settings.filtered_param_keys() == @default_keys
    end
  end
end
