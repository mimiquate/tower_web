defmodule TowerWeb.DB.Migration.V05 do
  @moduledoc false

  use Ecto.Migration

  def up do
    create table(:tower_web_settings, primary_key: false) do
      add(:id, :integer, primary_key: true, default: 1)
      add(:filtered_params, :map)
    end

    create(constraint(:tower_web_settings, :tower_web_settings_singleton, check: "id = 1"))
  end

  def down do
    drop(table(:tower_web_settings))
  end
end
