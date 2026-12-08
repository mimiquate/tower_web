defmodule TowerWeb.DB.Settings do
  @moduledoc false

  alias TowerWeb.DB.Repo
  alias TowerWeb.DB.Setting
  alias TowerWeb.DB.Setting.FilteredParams

  @settings_id 1

  def filtered_param_keys do
    case get_setting() do
      %Setting{filtered_params: %FilteredParams{keys: keys}} -> keys
      %Setting{filtered_params: nil} -> default_filtered_param_keys()
      nil -> default_filtered_param_keys()
    end
  end

  def update_filtered_param_keys(input) when is_binary(input) do
    keys = String.split(input, ",")
    changeset = Setting.changeset(%Setting{id: @settings_id}, %{filtered_params: %{keys: keys}})

    case Repo.repo().insert(changeset,
           on_conflict: {:replace, [:filtered_params]},
           conflict_target: :id
         ) do
      {:ok, %Setting{filtered_params: %FilteredParams{keys: keys}}} -> {:ok, keys}
      {:error, changeset} -> {:error, changeset}
    end
  end

  defp get_setting, do: Repo.repo().get(Setting, @settings_id)

  defp default_filtered_param_keys, do: %FilteredParams{}.keys
end
