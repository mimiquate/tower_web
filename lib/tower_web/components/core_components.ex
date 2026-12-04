defmodule TowerWeb.CoreComponents do
  @moduledoc false

  use Phoenix.Component

  alias TowerWeb.Live.DatetimeFormatter
  alias TowerWeb.Live.Filters
  alias TowerWeb.Live.Level
  alias TowerWeb.Live.Pagination
  alias TowerWeb.Stacktrace

  attr(:class, :string, default: "size-4")

  def check_icon(assigns) do
    ~H"""
    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class={@class}>
      <path stroke-linecap="round" stroke-linejoin="round" d="m4.5 12.75 6 6 9-13.5" />
    </svg>
    """
  end

  attr(:class, :string, default: "size-4")

  def undo_icon(assigns) do
    ~H"""
    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class={@class}>
      <path stroke-linecap="round" stroke-linejoin="round" d="M9 15 3 9m0 0 6-6M3 9h12a6 6 0 0 1 0 12h-3" />
    </svg>
    """
  end

  attr(:class, :string, default: "size-4")

  def merge_icon(assigns) do
    ~H"""
    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class={@class}>
      <circle cx="6" cy="6" r="2.5" />
      <circle cx="18" cy="18" r="2.5" />
      <path stroke-linecap="round" d="M6 8.5V16a2 2 0 0 0 2 2h5.5M15.5 18 18 15.5" />
    </svg>
    """
  end

  attr(:class, :string, default: "size-4")

  def circle_icon(assigns) do
    ~H"""
    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class={@class}>
      <circle cx="12" cy="12" r="9" />
    </svg>
    """
  end

  attr(:state, :atom, required: true)

  def state_badge(assigns) do
    ~H"""
    <.check_icon :if={@state == :resolved} class="size-4" />
    <.circle_icon :if={@state != :resolved} class="size-4" />
    {if @state == :resolved, do: "Resolved", else: "Unresolved"}
    """
  end

  attr(:class, :string, default: "size-4")

  def bell_icon(assigns) do
    ~H"""
    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class={@class}>
      <path
        stroke-linecap="round"
        stroke-linejoin="round"
        d="M14.857 17.082a23.848 23.848 0 0 0 5.454-1.31A8.967 8.967 0 0 1 18 9.75V9A6 6 0 0 0 6 9v.75a8.967 8.967 0 0 1-2.312 6.022c1.733.64 3.56 1.085 5.455 1.31m5.714 0a24.255 24.255 0 0 1-5.714 0m5.714 0a3 3 0 1 1-5.714 0"
      />
    </svg>
    """
  end

  attr(:class, :string, default: "size-4")

  def bell_slash_icon(assigns) do
    ~H"""
    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class={@class}>
      <path
        stroke-linecap="round"
        stroke-linejoin="round"
        d="M14.857 17.082a23.848 23.848 0 0 0 5.454-1.31A8.967 8.967 0 0 1 18 9.75V9A6 6 0 0 0 6 9v.75a8.967 8.967 0 0 1-2.312 6.022c1.733.64 3.56 1.085 5.455 1.31m5.714 0a24.255 24.255 0 0 1-5.714 0m5.714 0a3 3 0 1 1-5.714 0"
      />
      <path stroke-linecap="round" stroke-linejoin="round" d="M3 3l18 18" />
    </svg>
    """
  end

  attr(:muted, :boolean, required: true)

  def mute_badge(assigns) do
    ~H"""
    <.bell_slash_icon :if={@muted} class="size-4" />
    <.bell_icon :if={!@muted} class="size-4" />
    {if @muted, do: "Muted", else: "Unmuted"}
    """
  end

  attr(:class, :string, default: "size-4")

  def trash_icon(assigns) do
    ~H"""
    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class={@class}>
      <path
        stroke-linecap="round"
        stroke-linejoin="round"
        d="m14.74 9-.346 9m-4.788 0L9.26 9m9.968-3.21c.342.052.682.107 1.022.166m-1.022-.165L18.16 19.673a2.25 2.25 0 0 1-2.244 2.077H8.084a2.25 2.25 0 0 1-2.244-2.077L4.772 5.79m14.456 0a48.108 48.108 0 0 0-3.478-.397m-12 .562c.34-.059.68-.114 1.022-.165m0 0a48.11 48.11 0 0 1 3.478-.397m7.5 0v-.916c0-1.18-.91-2.164-2.09-2.201a51.964 51.964 0 0 0-3.32 0c-1.18.037-2.09 1.022-2.09 2.201v.916m7.5 0a48.667 48.667 0 0 0-7.5 0"
      />
    </svg>
    """
  end

  attr(:page, :integer, required: true)
  attr(:total_pages, :integer, required: true)
  attr(:page_path, :any, required: true)

  def pagination(assigns) do
    ~H"""
    <div :if={@total_pages > 1} class="flex items-center justify-start gap-2 mt-6 font-inter text-sm">
      <.link
        :if={@page > 1}
        patch={@page_path.(@page - 1)}
        class="text-tower-text-primary hover:text-white transition-colors"
      >
        Previous
      </.link>
      <span :if={@page == 1} class="text-gray-400">
        Previous
      </span>

      <div class="flex items-center gap-2">
        <%= for item <- Pagination.page_items(@page, @total_pages) do %>
          <%= if item == :ellipsis do %>
            <span class="min-w-7 h-7 px-2 flex items-center justify-center text-tower-text-primary">...</span>
          <% else %>
            <.link
              patch={@page_path.(item)}
              class={[
                "min-w-7 h-7 px-2 flex items-center justify-center text-tower-text-primary hover:text-white transition-colors",
                item == @page && "bg-tower-active"
              ]}
            >
              {item}
            </.link>
          <% end %>
        <% end %>
      </div>

      <.link
        :if={@page < @total_pages}
        patch={@page_path.(@page + 1)}
        class="text-tower-text-primary hover:text-white transition-colors"
      >
        Next
      </.link>
      <span :if={@page >= @total_pages} class="text-gray-400">
        Next
      </span>
    </div>
    """
  end

  attr(:title, :string, required: true)
  attr(:subtitle, :string, default: nil)

  def page_header(assigns) do
    ~H"""
    <div class="mb-8">
      <h1 class="text-lg font-roboto-slab font-light text-white">{@title}</h1>
      <p :if={@subtitle} class="font-roboto-slab font-light text-white mt-1 text-sm">{@subtitle}</p>
    </div>
    """
  end

  attr(:navigate, :string, required: true)

  def back_button(assigns) do
    ~H"""
    <.link navigate={@navigate} class="inline-flex items-center justify-center size-12 bg-tower-level-bg mb-6">
      <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="size-6 hover:size-7 text-white">
        <path stroke-linecap="round" stroke-linejoin="round" d="M10.5 19.5 3 12m0 0 7.5-7.5M3 12h18" />
      </svg>
    </.link>
    """
  end

  attr(:flash, :map, required: true)

  def flash_messages(assigns) do
    ~H"""
    <div
      :if={Phoenix.Flash.get(@flash, :info)}
      id="flash-info"
      class="fixed top-4 right-4 max-w-sm px-4 py-3 bg-green-950 border border-green-400 rounded-lg shadow-lg text-green-300 text-sm flex items-center gap-3 cursor-pointer z-50"
      phx-click="lv:clear-flash"
      phx-value-key="info"
    >
      <svg class="w-5 h-5 flex-shrink-0" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
      </svg>
      <span>{Phoenix.Flash.get(@flash, :info)}</span>
    </div>
    <div
      :if={Phoenix.Flash.get(@flash, :error)}
      id="flash-error"
      class="fixed top-4 right-4 max-w-sm px-4 py-3 bg-red-950 border border-red-400 rounded-lg shadow-lg text-red-300 text-sm flex items-center gap-3 cursor-pointer z-50"
      phx-click="lv:clear-flash"
      phx-value-key="error"
    >
      <svg class="w-5 h-5 flex-shrink-0" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
      </svg>
      <span>{Phoenix.Flash.get(@flash, :error)}</span>
    </div>
    """
  end

  attr(:search_query, :string, required: true)

  def search_filter(assigns) do
    ~H"""
    <form phx-change="search" phx-submit="search" class="w-full h-12 px-3 py-2 flex items-center gap-2 border border-tower-line-color">
      <svg class="w-6 h-6 text-tower-text-secondary" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
      </svg>
      <input
        type="text"
        placeholder="Search items"
        phx-debounce="300"
        name="query"
        value={@search_query}
        class="flex-1 bg-transparent font-inter text-sm text-tower-text-secondary placeholder-tower-text-secondary outline-none"
      />
    </form>
    """
  end

  attr(:datetime_range_options, :list, required: true)
  attr(:datetime_range_param, :string, required: true)
  attr(:datetime_range_from, :string, default: "")
  attr(:datetime_range_to, :string, default: "")
  attr(:datetime_range_custom_open, :boolean, default: false)
  attr(:datetime_range_menu_open, :boolean, required: true)

  def date_range_filter(assigns) do
    ~H"""
    <div class="relative flex items-center gap-2" phx-click-away="close_datetime_menu">
      <span class="font-inter font-light text-sm text-white">Date:</span>

      <button
        type="button"
        phx-click="toggle_datetime_menu"
        class="flex items-center gap-2 bg-tower-active font-inter font-light text-sm text-white px-2 py-1 cursor-pointer whitespace-nowrap shrink-0"
      >
        {Filters.datetime_range_label(@datetime_range_param, @datetime_range_from, @datetime_range_to)}
        <.chevron_down_icon class="size-[16px]" />
      </button>

      <div :if={@datetime_range_menu_open} class="absolute left-0 top-full mt-1 z-10 min-w-full bg-tower-bg border border-tower-line-color">
        <button
          :for={{label, value} <- @datetime_range_options}
          type="button"
          phx-click="filter_datetime_range"
          phx-value-datetime_range={value}
          class={[
            "block w-full text-left px-2 py-1 font-inter font-light text-sm text-white cursor-pointer whitespace-nowrap",
            if(@datetime_range_param == value, do: "bg-tower-active", else: "bg-transparent hover:bg-tower-line-color")
          ]}
        >
          {label}
        </button>

        <div class="relative">
          <button
            type="button"
            phx-click="toggle_custom_range"
            class={[
              "flex items-center justify-between gap-2 w-full text-left px-2 py-1 font-inter font-light text-sm text-white cursor-pointer whitespace-nowrap",
              if(@datetime_range_param == "custom", do: "bg-tower-active", else: "bg-transparent hover:bg-tower-line-color")
            ]}
          >
            Custom
            <.chevron_down_icon class={"size-[14px] -rotate-90#{if @datetime_range_custom_open, do: " rotate-0", else: ""}"} />
          </button>

          <form
            :if={@datetime_range_custom_open}
            phx-submit="filter_datetime_range_custom"
            class="absolute left-full top-0 ml-1 z-10 flex flex-col gap-3 p-3 min-w-max bg-tower-bg border border-tower-line-color"
          >
            <div class="flex items-start gap-3">
              <.custom_date_input label="Start Date" name="from" value={@datetime_range_from} />
              <.custom_date_input label="End Date" name="to" value={@datetime_range_to} />
            </div>
            <button type="submit" class="font-inter font-light text-sm text-white bg-tower-line-color hover:bg-tower-active py-1 px-2 cursor-pointer">
              Apply
            </button>
          </form>
        </div>
      </div>
    </div>
    """
  end

  attr(:label, :string, required: true)
  attr(:name, :string, required: true)
  attr(:value, :string, required: true)

  defp custom_date_input(assigns) do
    ~H"""
    <label class="flex flex-col gap-1">
      <span class="font-inter font-light text-xs text-tower-text-secondary">{@label}</span>
      <input
        type="text"
        name={@name}
        value={@value}
        placeholder="YYYY-MM-DD HH:MM:SS"
        autocomplete="off"
        class="font-inter font-light text-sm text-white placeholder-tower-text-secondary bg-transparent border border-tower-line-color py-1.5 px-2 outline-none focus:border-tower-active w-[190px]"
      />
    </label>
    """
  end

  attr(:levels, :list, required: true)
  attr(:selected_level, :string, default: nil)

  def level_filter(assigns) do
    ~H"""
    <div class="flex items-center gap-2 shrink-0">
      <span class="font-inter font-light text-sm text-white">Level:</span>
      <div class="flex items-center gap-4">
        <button
          :for={level <- @levels}
          type="button"
          phx-click="filter_level"
          phx-value-level={level}
          class={[
            "font-inter font-light text-sm text-white border border-tower-line-color py-1 px-2 cursor-pointer capitalize",
            if(@selected_level == level, do: "bg-tower-active", else: "bg-transparent")
          ]}
        >
          {level}
        </button>
      </div>
    </div>
    """
  end

  attr(:label, :string, default: "Issue ID")
  attr(:issue_ids_filtered, :list, default: [])

  def issue_id_filter(assigns) do
    ~H"""
    <div class="flex items-center gap-2 shrink-0">
      <span class="font-inter font-light text-sm text-white whitespace-nowrap">{@label}:</span>
      <form phx-submit="filter_issue_id" class="flex items-center">
        <input
          type="text"
          id={"issue-id-filter-input-#{Enum.join(@issue_ids_filtered, ",")}"}
          placeholder={"Type #{@label} and press Enter"}
          name="issue_id_filter"
          value=""
          class="font-inter font-light text-sm text-white placeholder-tower-text-secondary bg-transparent border border-tower-line-color py-1 px-2 outline-none w-[180px]"
        />
      </form>
    </div>
    """
  end

  attr(:search_query, :string, required: true)
  attr(:selected_level, :string, default: nil)
  attr(:issue_ids_filtered, :list, default: [])
  attr(:issue_id_label, :string, default: "Issue ID")

  def active_filters_row(assigns) do
    ~H"""
    <div
      :if={@search_query != "" or @selected_level != nil or @issue_ids_filtered != []}
      class="flex items-center gap-2 shrink-0"
    >
      <span class="font-inter font-light text-sm text-white whitespace-nowrap">Active filters:</span>
      <div class="border-l border-tower-line-color h-7"></div>
    </div>

    <.active_filter_tag :if={@search_query != ""} value={@search_query} type="search" />
    <.active_filter_tag :if={@selected_level != nil} value={@selected_level} type="level" class="capitalize" />

    <div :if={@issue_ids_filtered != []} class="flex items-center gap-2 shrink-0">
      <span class="font-inter font-light text-sm text-white whitespace-nowrap">{@issue_id_label}:</span>
      <div class="border-l border-tower-line-color h-7"></div>
    </div>

    <.active_filter_tag :for={issue_id <- @issue_ids_filtered} value={issue_id} type="issue_id" id={issue_id} />

    <div
      :if={@search_query != "" or @selected_level != nil or @issue_ids_filtered != []}
      class="flex items-center gap-2 shrink-0"
    >
      <div class="border-l border-tower-line-color h-7"></div>
      <button
        type="button"
        phx-click="clear_filter"
        phx-value-type="all"
        class="font-inter font-light text-sm text-white cursor-pointer flex items-center gap-1 whitespace-nowrap"
      >
        Clear filter
        <.close_icon />
      </button>
    </div>
    """
  end

  attr(:search_query, :string, required: true)
  attr(:datetime_range_options, :list, required: true)
  attr(:datetime_range_param, :string, required: true)
  attr(:datetime_range_from, :string, required: true)
  attr(:datetime_range_to, :string, required: true)
  attr(:datetime_range_menu_open, :boolean, required: true)
  attr(:datetime_range_custom_open, :boolean, required: true)
  attr(:levels, :list, required: true)
  attr(:selected_level, :string, default: nil)
  attr(:issue_ids_filtered, :list, default: [])
  attr(:issue_id_label, :string, default: "Issue ID")

  def filters_panel(assigns) do
    ~H"""
    <div class="flex flex-col gap-3 mb-4">
      <.search_filter search_query={@search_query} />

      <div class="w-full px-3 py-2 gap-3 border border-tower-line-color">
        <div class="flex flex-wrap items-center gap-3">
          <.date_range_filter
            datetime_range_options={@datetime_range_options}
            datetime_range_param={@datetime_range_param}
            datetime_range_from={@datetime_range_from}
            datetime_range_to={@datetime_range_to}
            datetime_range_custom_open={@datetime_range_custom_open}
            datetime_range_menu_open={@datetime_range_menu_open}
          />

          <div class="border-l border-tower-line-color h-7"></div>

          <.level_filter levels={@levels} selected_level={@selected_level} />

          <div class="border-l border-tower-line-color h-full"></div>

          <.issue_id_filter issue_ids_filtered={@issue_ids_filtered} />

          <div
            :if={@search_query != "" or @selected_level != nil or @issue_ids_filtered != []}
            class="border-l border-tower-line-color h-7"
          >
          </div>

          <.active_filters_row
            search_query={@search_query}
            selected_level={@selected_level}
            issue_ids_filtered={@issue_ids_filtered}
            issue_id_label={@issue_id_label}
          />
        </div>
      </div>
    </div>
    """
  end

  attr(:empty, :boolean, required: true)
  attr(:search_query, :string, required: true)
  attr(:selected_level, :string, default: nil)
  attr(:datetime_range_param, :string, required: true)
  attr(:issue_ids_filtered, :list, default: [])
  attr(:label, :string, required: true)

  def list_empty_state(assigns) do
    ~H"""
    <div
      :if={
        @empty and
          not Filters.any_active?(search: @search_query, level: @selected_level, datetime_range: @datetime_range_param, id: @issue_ids_filtered)
      }
      class="text-gray-400"
    >
      No {@label} recorded yet.
    </div>
    <div
      :if={
        @empty and
          Filters.any_active?(search: @search_query, level: @selected_level, datetime_range: @datetime_range_param, id: @issue_ids_filtered)
      }
      class="text-gray-400"
    >
      No matching {@label} found.
    </div>
    """
  end

  attr(:value, :any, required: true)
  attr(:type, :string, required: true)
  attr(:class, :string, default: "")
  attr(:id, :string, default: nil)

  def active_filter_tag(assigns) do
    ~H"""
    <button
      type="button"
      phx-click="clear_filter"
      phx-value-type={@type}
      phx-value-id={@id}
      class={["font-inter font-light text-sm text-white bg-tower-line-color max-w-[130px] h-7 py-1 px-2 flex items-center justify-center gap-1 cursor-pointer shrink-0", @class]}
    >
      <span class="truncate">{@value}</span>
      <.close_icon />
    </button>
    """
  end

  attr(:class, :string, default: "w-3 h-3 flex-shrink-0")

  def close_icon(assigns) do
    ~H"""
    <svg class={@class} xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
    </svg>
    """
  end

  attr(:class, :string, default: nil)

  def warning_icon(assigns) do
    ~H"""
    <svg class={@class} xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor">
      <path
        stroke-linecap="round"
        stroke-linejoin="round"
        d="M12 9v3.75m-9.303 3.376c-.866 1.5.217 3.374 1.948 3.374h14.71c1.73 0 2.813-1.874 1.948-3.374L13.949 3.378c-.866-1.5-3.032-1.5-3.898 0L2.697 16.126ZM12 15.75h.007v.008H12v-.008Z"
      />
    </svg>
    """
  end

  attr(:class, :string, default: nil)

  def info_icon(assigns) do
    ~H"""
    <svg class={@class} xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor">
      <path
        stroke-linecap="round"
        stroke-linejoin="round"
        d="M11.25 11.25l.041-.02a.75.75 0 011.063.852l-.708 2.836a.75.75 0 001.063.853l.041-.021M21 12a9 9 0 11-18 0 9 9 0 0118 0zm-9-3.75h.008v.008H12V8.25z"
      />
    </svg>
    """
  end

  attr(:show, :boolean, required: true)
  attr(:title, :string, default: "Delete occurrence?")

  attr(:description, :string,
    default: "Are you sure you want to delete this occurrence? This action cannot be undone."
  )

  attr(:cancel_event, :string, required: true)
  attr(:confirm_event, :string, required: true)
  attr(:cancel_label, :string, default: "Cancel")
  attr(:confirm_label, :string, default: "Delete")
  attr(:tone, :atom, values: [:destructive, :reversible], default: :destructive)

  def confirm_modal(assigns) do
    ~H"""
    <div :if={@show} class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black bg-opacity-50" phx-click={@cancel_event}></div>
      <div class="relative bg-tower-level-bg flex flex-col gap-3 px-6 py-3 max-w-md w-full">
        <div class="flex items-start justify-between w-full">
          <div class="flex flex-col gap-2 items-start">
            <.warning_icon :if={@tone == :destructive} class="size-6 text-red-500" />
            <.merge_icon :if={@tone == :reversible} class="size-6 text-[#2F5CD3]" />
            <p class="font-roboto-slab text-base text-white">{@title}</p>
          </div>
          <button type="button" phx-click={@cancel_event} class="shrink-0 text-white">
            <.close_icon class="size-4" />
          </button>
        </div>

        <p class="font-inter text-sm text-tower-text-secondary">{@description}</p>

        <div class="border-t border-tower-line-color w-full"></div>

        <div class="flex items-center gap-3 w-full">
          <button
            type="button"
            phx-click={@cancel_event}
            class="flex-1 font-inter text-sm text-tower-text-secondary border border-tower-text-secondary px-2 py-1 hover:bg-tower-text-secondary/10"
          >
            {@cancel_label}
          </button>
          <button
            type="button"
            phx-click={@confirm_event}
            class={[
              "flex-1 font-inter text-sm px-2 py-1",
              @tone == :destructive && "text-red-500 border border-red-500 hover:bg-red-400/10",
              @tone == :reversible && "text-[#2F5CD3] border border-[#2F5CD3] hover:bg-[#2F5CD3]/10"
            ]}
          >
            {@confirm_label}
          </button>
        </div>
      </div>
    </div>
    """
  end

  attr(:size, :atom, values: [:sm, :lg], default: :sm)
  attr(:rest, :global, include: ~w(phx-click))
  slot(:inner_block, required: false)

  def delete_button(assigns) do
    ~H"""
    <button
      type="button"
      class={[
        "font-inter text-sm font-normal text-red-500 border border-red-500",
        @size == :sm && "px-2 hover:bg-red-400/10",
        @size == :lg && "h-8 w-8 inline-flex items-center justify-center bg-red-700"
      ]}
      {@rest}
    >
      <.trash_icon :if={@size == :lg} class="size-5 text-white" />
      {if @size != :lg, do: render_slot(@inner_block)}
    </button>
    """
  end

  attr(:rest, :global, include: ~w(phx-click))
  slot(:inner_block, required: true)

  def merge_button(assigns) do
    ~H"""
    <button
      type="button"
      class="flex items-center justify-center w-20 h-8 px-2 font-inter text-sm font-normal whitespace-nowrap bg-[#2F5CD3] text-white hover:bg-[#2F5CD3]/80"
      {@rest}
    >
      {render_slot(@inner_block)}
    </button>
    """
  end

  attr(:selected_count, :integer, required: true)
  attr(:item_label, :string, required: true)
  attr(:delete_event, :string, default: "show_delete_modal")

  def bulk_delete_toolbar(assigns) do
    ~H"""
    <span :if={@selected_count > 0} class="font-inter text-sm font-normal text-tower-text-secondary">
      {@selected_count} {@item_label} selected
    </span>
    <.delete_button :if={@selected_count > 0} size={:lg} phx-click={@delete_event}>Delete</.delete_button>
    """
  end

  attr(:rows, :list, required: true)
  slot(:header, required: true)
  slot(:row, required: true)

  def data_table(assigns) do
    ~H"""
    <table :if={@rows != []} class="w-full text-left">
      <thead class="text-tower-text-primary font-roboto-slab border-b border-tower-line-color">
        <tr>{render_slot(@header)}</tr>
      </thead>
      <tbody class="font-inter">
        <tr
          :for={row <- @rows}
          class="border-b border-tower-line-color h-24 overflow-hidden hover:border-b-[0.5px] hover:border-[#444] hover:bg-[rgba(74,88,120,0.15)]"
        >
          {render_slot(@row, row)}
        </tr>
      </tbody>
    </table>
    """
  end

  attr(:reason, :string, required: true)
  attr(:expanded, :boolean, required: true)
  attr(:max_length, :integer, default: 500)

  def expandable_reason(assigns) do
    ~H"""
    <pre class="text-sm font-inter text-tower-text-secondary whitespace-pre-wrap">{if @expanded, do: @reason, else: truncate_reason(@reason, @max_length)}</pre>
    <button
      :if={String.length(@reason) > @max_length}
      phx-click="toggle_reason"
      class="inline-flex items-center gap-1 text-sm text-tower-text-secondary hover:text-white mt-2 transition-colors"
    >
      <span class="underline">{if @expanded, do: "Show less", else: "Show more"}</span>
      <svg
        xmlns="http://www.w3.org/2000/svg"
        fill="none"
        viewBox="0 0 24 24"
        stroke-width="2"
        stroke="currentColor"
        class={["size-4 transition-transform", @expanded && "rotate-180"]}
      >
        <path stroke-linecap="round" stroke-linejoin="round" d="m19.5 8.25-7.5 7.5-7.5-7.5" />
      </svg>
    </button>
    """
  end

  defp truncate_reason(reason, max_length) do
    if String.length(reason) > max_length do
      String.slice(reason, 0, max_length) <> "..."
    else
      reason
    end
  end

  attr(:checked, :boolean, required: true)

  def select_all_checkbox(assigns) do
    ~H"""
    <input type="checkbox" phx-click="toggle_select_all" checked={@checked} class="accent-tower-active [color-scheme:dark]" />
    """
  end

  attr(:id, :any, required: true)
  attr(:checked, :boolean, required: true)

  def row_checkbox(assigns) do
    ~H"""
    <input
      type="checkbox"
      phx-click="toggle_select"
      phx-value-id={@id}
      checked={@checked}
      class={["accent-tower-active [color-scheme:dark]", @checked && "opacity-100"]}
    />
    """
  end

  attr(:level, :string, required: true)

  def level_badge(assigns) do
    ~H"""
    <span class={["bg-tower-level-bg w-[132px] h-7 px-2 py-1 text-sm inline-flex items-center justify-center", Level.level_class(@level)]}>
      {@level}
    </span>
    """
  end

  attr(:datetime, :any, required: true)

  def datetime_stack(assigns) do
    ~H"""
    <div class="flex flex-col">
      <span class="text-sm text-tower-text-secondary">{DatetimeFormatter.format_date(@datetime)}</span>
      <span class="text-xs text-tower-text-secondary">{DatetimeFormatter.format_time(@datetime)}</span>
    </div>
    """
  end

  attr(:navigate, :string, required: true)
  attr(:id, :any, required: true)

  def id_link(assigns) do
    ~H"""
    <.link navigate={@navigate} class="text-sm text-tower-text-primary transition-all cursor-pointer inline-block w-fit hover:underline">
      #{@id}
    </.link>
    """
  end

  attr(:stacktrace, :any, required: true)

  def last_stacktrace_line(assigns) do
    assigns =
      assign(
        assigns,
        :line,
        Stacktrace.pick_and_format_last_stacktrace_frame(assigns.stacktrace)
      )

    ~H"""
    <span :if={@line} class="text-xs text-tower-text-secondary line-clamp-1">{@line}</span>
    """
  end

  attr(:class, :string, default: nil)

  def chevron_down_icon(assigns) do
    ~H"""
    <svg class={@class} viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
      <path d="M12 15.0538L6.34625 9.4L7.4 8.34625L12 12.9463L16.6 8.34625L17.6538 9.4L12 15.0538Z" fill="white" />
    </svg>
    """
  end

  attr(:title, :string, default: "Occurrences Over Time")
  attr(:datetimes, :list, required: true)
  attr(:datetime_range, :any, required: true)

  def occurrences_chart(assigns) do
    assigns = assign(assigns, :chart, build_chart_data(assigns.datetimes, assigns.datetime_range))

    ~H"""
    <div class="border border-tower-line-color p-4">
      <p class="font-roboto-slab text-sm text-white mb-3">{@title}</p>
      <svg viewBox={"0 0 #{@chart.width} #{@chart.height}"} class="w-full h-auto">
        <line
          :for={label <- @chart.y_labels}
          x1={@chart.plot_left}
          y1={label.y}
          x2={@chart.plot_right}
          y2={label.y}
          stroke="#444"
          stroke-dasharray="2,2"
        />
        <text :for={label <- @chart.y_labels} x={@chart.plot_left - 6} y={label.y + 3} fill="#a1a1a1" font-size="9" text-anchor="end">{label.label}</text>
        <text :for={label <- @chart.x_labels} x={label.x} y={@chart.plot_bottom + 16} fill="#a1a1a1" font-size="9" text-anchor="middle">{label.label}</text>
        <polyline points={Enum.map_join(@chart.points, " ", fn point -> "#{point.x},#{point.y}" end)} fill="none" stroke="#51a2ff" stroke-width="1" />
        <rect :for={point <- @chart.points} x={point.x - 3} y={point.y - 3} width="6" height="6" fill="#51a2ff">
          <title>{"#{point.count} occurrence#{if point.count != 1, do: "s"} — #{point.label}"}</title>
        </rect>
      </svg>
    </div>
    """
  end

  @chart_width 720
  @chart_height 260
  @chart_padding_left 36
  @chart_padding_right 24
  @chart_padding_top 12
  @chart_padding_bottom 24

  @target_buckets 10

  @nice_steps [
    60,
    300,
    900,
    1_800,
    3_600,
    10_800,
    21_600,
    43_200,
    86_400,
    172_800,
    259_200,
    604_800,
    2_592_000
  ]

  defp build_chart_data(datetimes, {from, to}) do
    step = granularity(from, to)
    grid_from = floor_to_step(from, step)
    count = bucket_count(grid_from, to, step)
    starts = bucket_starts(grid_from, count, step)
    counts = aggregate(datetimes, grid_from, step, count)
    # first point to last point, so the chart always fills the full width
    duration_us = max((count - 1) * step * 1_000_000, 1)

    plot = %{
      left: @chart_padding_left,
      right: @chart_width - @chart_padding_right,
      width: @chart_width - @chart_padding_left - @chart_padding_right,
      bottom: @chart_height - @chart_padding_bottom,
      height: @chart_height - @chart_padding_top - @chart_padding_bottom
    }

    chart_max = counts |> Enum.max() |> chart_max_value()

    x_labels = build_x_labels(starts, grid_from, duration_us, axis_label_mode(from, to), plot)
    y_labels = build_y_labels(chart_max, plot)
    points = build_points(starts, counts, grid_from, duration_us, step, chart_max, plot)

    %{
      width: @chart_width,
      height: @chart_height,
      plot_left: plot.left,
      plot_right: plot.right,
      plot_bottom: plot.bottom,
      points: points,
      x_labels: x_labels,
      y_labels: y_labels
    }
  end

  # smallest step (1m, 5m, 15m, ... 1d, 7d, 30d) that keeps the chart under ~10 buckets
  defp granularity(from, to) do
    duration = DateTime.diff(to, from, :second)

    Enum.find(@nice_steps, List.last(@nice_steps), fn step ->
      duration <= step * @target_buckets
    end)
  end

  # snaps down to the grid, e.g. 12:37 -> 12:30 for a 15-min step
  defp floor_to_step(datetime, step) do
    unix = DateTime.to_unix(datetime, :second)
    DateTime.from_unix!(div(unix, step) * step, :second)
  end

  # calculates the number of time buckets needed from grid_from to to, rounding up partial buckets.
  defp bucket_count(grid_from, to, step) do
    diff = DateTime.diff(to, grid_from, :second)
    whole = div(diff, step)
    if rem(diff, step) == 0, do: whole, else: whole + 1
  end

  # the start time of every bucket, e.g. 12:30, 12:45, 13:00, ...
  defp bucket_starts(grid_from, count, step) do
    for offset <- 0..(count - 1), do: DateTime.add(grid_from, offset * step, :second)
  end

  # counts how many events fall into each bucket
  defp aggregate(datetimes, grid_from, step, count) do
    frequencies =
      Enum.frequencies_by(datetimes, fn datetime ->
        DateTime.diff(datetime, grid_from, :second)
        |> div(step)
        |> min(count - 1)
      end)

    for index <- 0..(count - 1), do: Map.get(frequencies, index, 0)
  end

  @one_day_in_seconds 86_400
  @five_days_in_seconds 5 * 86_400

  defp axis_label_mode(from, to) do
    duration = DateTime.diff(to, from, :second)
    same_date? = DateTime.to_date(from) == DateTime.to_date(to)

    cond do
      duration < @one_day_in_seconds and same_date? -> :hours_only
      duration < @five_days_in_seconds -> :date_and_hour
      true -> :date_only
    end
  end

  defp build_x_labels(bucket_starts, grid_from, duration_us, mode, plot) do
    bucket_starts
    |> Enum.map_reduce(nil, fn start, previous_date ->
      date = DateTime.to_date(start)
      x = time_to_x(start, grid_from, duration_us, plot)
      label = axis_label(start, mode, date, previous_date)

      {%{x: Float.round(x, 2), label: label}, date}
    end)
    |> elem(0)
  end

  defp axis_label(datetime, :hours_only, _date, _previous_date),
    do: Calendar.strftime(datetime, "%-I:%M %p")

  defp axis_label(datetime, :date_and_hour, _date, nil),
    do: Calendar.strftime(datetime, "%-I:%M %p")

  defp axis_label(datetime, :date_and_hour, date, date),
    do: Calendar.strftime(datetime, "%-I:%M %p")

  defp axis_label(datetime, :date_and_hour, _date, _previous_date),
    do: Calendar.strftime(datetime, "%b %d")

  defp axis_label(datetime, :date_only, date, date),
    do: Calendar.strftime(datetime, "%-I:%M %p")

  defp axis_label(datetime, :date_only, _date, _previous_date),
    do: Calendar.strftime(datetime, "%b %d")

  # tooltip text: always show the date too when buckets are sub-day, so
  # hovering a point on a multi-day chart isn't ambiguous about which day
  defp tooltip_label(datetime, step) when step < @one_day_in_seconds,
    do: Calendar.strftime(datetime, "%b %d, %-I:%M %p")

  defp tooltip_label(datetime, _step), do: Calendar.strftime(datetime, "%b %d")

  defp build_y_labels(chart_max, plot) do
    for fraction <- [0.0, 0.25, 0.5, 0.75, 1.0] do
      %{
        y: Float.round(plot.bottom - fraction * plot.height, 2),
        label: round(chart_max * fraction)
      }
    end
  end

  defp build_points(bucket_starts, counts, grid_from, duration_us, step, chart_max, plot) do
    bucket_starts
    |> Enum.zip(counts)
    |> Enum.map(fn {bucket, count} ->
      x = time_to_x(bucket, grid_from, duration_us, plot)
      y = plot.bottom - count / chart_max * plot.height

      %{
        x: Float.round(x, 2),
        y: Float.round(y, 2),
        count: count,
        label: tooltip_label(bucket, step)
      }
    end)
  end

  # converts a datetime into its X position based on its relative position in the time range
  defp time_to_x(datetime, grid_from, duration_us, plot) do
    fraction = DateTime.diff(datetime, grid_from, :microsecond) / duration_us
    plot.left + fraction * plot.width
  end

  defp chart_max_value(0), do: 4

  defp chart_max_value(max_count) do
    step = if max_count <= 20, do: 4, else: 20
    ceil(max_count / step) * step
  end
end
