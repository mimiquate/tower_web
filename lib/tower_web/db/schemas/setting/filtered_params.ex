defmodule TowerWeb.DB.Setting.FilteredParams do
  @moduledoc false

  use Ecto.Schema

  import Ecto.Changeset

  @key_format ~r/^[a-z0-9_\-]+$/

  @default_keys ~w(
    password password_confirmation token secret api_key
    authorization credit_card cvv
  )

  @primary_key false

  embedded_schema do
    field(:keys, {:array, :string}, default: @default_keys)
  end

  def changeset(filtered_params, attrs) do
    filtered_params
    |> cast(attrs, [:keys])
    |> update_change(:keys, &normalize_keys/1)
    |> validate_change(:keys, fn :keys, keys ->
      if Enum.all?(keys, &Regex.match?(@key_format, &1)),
        do: [],
        else: [keys: "Invalid params format"]
    end)
  end

  defp normalize_keys(keys) do
    keys
    |> Enum.map(fn key -> key |> String.trim() |> String.downcase() end)
    |> Enum.reject(&(&1 == ""))
    |> Enum.uniq()
  end
end
