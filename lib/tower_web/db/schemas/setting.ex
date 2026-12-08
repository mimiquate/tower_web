defmodule TowerWeb.DB.Setting do
  @moduledoc false

  use Ecto.Schema

  import Ecto.Changeset

  alias TowerWeb.DB.Setting.FilteredParams

  @primary_key {:id, :integer, autogenerate: false}

  schema "tower_web_settings" do
    embeds_one(:filtered_params, FilteredParams, on_replace: :update)
  end

  def changeset(setting, attrs) do
    setting
    |> cast(attrs, [])
    |> cast_embed(:filtered_params)
  end
end
