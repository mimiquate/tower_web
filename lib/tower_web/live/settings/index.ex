defmodule TowerWeb.Live.Settings.Index do
  use TowerWeb.Web, :live_view

  alias TowerWeb.DB.Settings

  @impl Phoenix.LiveView
  def mount(_params, session, socket) do
    {:ok,
     assign(socket,
       base_path: session["base_path"],
       filtered_params: Enum.join(Settings.filtered_param_keys(), ", ")
     )}
  end

  @impl Phoenix.LiveView
  def handle_info(:clear_flash, socket) do
    {:noreply, clear_flash(socket)}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <.flash_messages flash={@flash} />

    <.page_header title="Settings" subtitle="Manage your project configuration and preferences" />

    <form phx-submit="save" class="flex flex-col gap-3 pt-6 border-t border-tower-line-color">
      <label for="filtered_params" class="font-roboto-slab font-light text-white text-base">
        Filtered params
      </label>
      <input
        id="filtered_params"
        type="text"
        name="filtered_params"
        value={@filtered_params}
        placeholder="e.g. ssn, phone_number"
        class="w-full h-12 px-3 bg-transparent border border-tower-line-color font-inter text-sm text-white placeholder-tower-text-secondary outline-none focus:border-tower-text-secondary"
      />
      <p class="font-inter text-xs text-tower-text-secondary">Changes apply to new occurrences only.</p>
      <button
        type="submit"
        class="self-end h-8 px-4 font-inter text-sm bg-[#2F5CD3] text-white hover:bg-[#2F5CD3]/80"
      >
        Save
      </button>
    </form>
    """
  end

  @impl Phoenix.LiveView
  def handle_event("save", %{"filtered_params" => filtered_params}, socket) do
    Process.send_after(self(), :clear_flash, 3000)

    case Settings.update_filtered_param_keys(filtered_params) do
      {:ok, keys} ->
        {:noreply,
         socket
         |> clear_flash()
         |> assign(filtered_params: Enum.join(keys, ", "))
         |> put_flash(:info, "Settings saved")}

      {:error, changeset} ->
        {:noreply,
         socket
         |> clear_flash()
         |> assign(filtered_params: filtered_params)
         |> put_flash(:error, error_message(changeset))}
    end
  end

  defp error_message(changeset) do
    case Ecto.Changeset.traverse_errors(changeset, fn {msg, _opts} -> msg end) do
      %{filtered_params: %{keys: [message | _]}} -> message
      _ -> "Failed to save settings"
    end
  end
end
