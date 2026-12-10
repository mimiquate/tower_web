defmodule TowerWeb.Live.Issues.ShowTest do
  use TowerWeb.DB.DataCase

  import Phoenix.LiveViewTest

  alias TowerWeb.DB.Events
  alias TowerWeb.DB.Issues
  alias TowerWeb.Live.Issues.Show

  describe "index to show navigation" do
    test "show page displays the correct issue info" do
      now = DateTime.utc_now() |> DateTime.truncate(:second)

      {:ok, %{event: older_event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: DateTime.add(now, -5, :day),
          level: :warning,
          kind: :error,
          reason: %RuntimeError{message: "First occurrence message"}
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: DateTime.add(now, -1, :day),
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "Latest error message"}
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: DateTime.add(now, -45, :day),
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "Old occurrence outside chart range"}
        })

      {:ok, _other_issue_event} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 3,
          datetime: DateTime.add(now, -1, :day),
          level: :error,
          kind: :error,
          reason: %ArgumentError{message: "Unrelated issue message"}
        })

      socket = %Phoenix.LiveView.Socket{assigns: %{flash: %{}, __changed__: %{}}}

      issue_id = to_string(older_event.issue_id)

      {:ok, socket} = Show.mount(%{"id" => issue_id}, %{"base_path" => "/tower"}, socket)
      {:noreply, socket} = Show.handle_params(%{}, "/tower/issues/#{issue_id}", socket)

      assert socket.assigns.issue.last_event.normalized_reason =~ "Latest error message"
      assert socket.assigns.issue.last_event.level == :error
      assert socket.assigns.issue.count_events == 3

      html = render_component(&Show.render/1, socket.assigns)

      assert html =~ "ID: ##{issue_id}"
      assert html =~ "Occurrences (3)"

      # the recent occurrences list shows every event for this issue
      assert html =~ "First occurrence message"
      assert html =~ "Latest error message"
      assert html =~ "Old occurrence outside chart range"

      # Verify unrelated issue is NOT displayed
      refute html =~ "Unrelated issue message"

      refute html =~ "The chart is not displayed because there are more than 500 occurrences."
      assert html =~ "<polyline"
    end

    test "shows a warning instead of the chart when show_chart is false" do
      {:ok, %{event: event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: DateTime.utc_now() |> DateTime.truncate(:second),
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "Some error"}
        })

      socket = %Phoenix.LiveView.Socket{assigns: %{flash: %{}, __changed__: %{}}}
      issue_id = to_string(event.issue_id)

      {:ok, socket} = Show.mount(%{"id" => issue_id}, %{"base_path" => "/tower"}, socket)
      {:noreply, socket} = Show.handle_params(%{}, "/tower/issues/#{issue_id}", socket)

      over_limit_issue = %{socket.assigns.issue | count_events: 600}
      over_limit_assigns = %{socket.assigns | issue: over_limit_issue, show_chart: false}

      html = render_component(&Show.render/1, over_limit_assigns)

      assert html =~ "The chart is not displayed because there are more than 500 occurrences."
      refute html =~ "<polyline"
    end
  end

  describe "delete issue" do
    test "deletes all of the issue's events and redirects to list page with success flash" do
      {:ok, %{event: event1}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2024-03-15 10:30:00Z],
          level: :error,
          kind: :message,
          reason: "Occurrence to delete 1"
        })

      {:ok, _event2} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2024-03-15 11:30:00Z],
          level: :error,
          kind: :message,
          reason: "Occurrence to delete 2"
        })

      {:ok, %{event: kept_event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: ~U[2024-03-15 12:30:00Z],
          level: :error,
          kind: :throw,
          reason: "Unrelated occurrence"
        })

      issue = Issues.get_issue(event1.issue_id)

      socket = %Phoenix.LiveView.Socket{
        assigns: %{
          issue: issue,
          base_path: "/tower",
          issues_base_path: "/tower/issues",
          show_delete_modal: true,
          flash: %{},
          __changed__: %{}
        },
        redirected: nil
      }

      {:noreply, updated_socket} = Show.handle_event("confirm_delete", %{}, socket)

      assert Events.list_events(filters: [issue_id: [event1.issue_id]]) == []

      remaining_ids =
        Events.list_events() |> Enum.map(& &1.id)

      assert remaining_ids == [kept_event.id]

      assert updated_socket.redirected ==
               {:live, :redirect, %{to: "/tower/issues", kind: :push}}

      assert updated_socket.assigns.flash["info"] == "Issue deleted successfully"
    end
  end

  describe "toggle issue state" do
    test "toggles the dropdown open and marks an issue resolved, then back to unresolved" do
      {:ok, %{event: event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2024-03-15 10:30:00Z],
          level: :error,
          kind: :message,
          reason: "Some error"
        })

      issue = Issues.get_issue(event.issue_id)
      assert issue.state == :unresolved

      socket = %Phoenix.LiveView.Socket{
        assigns: %{issue: issue, dropdown_open: false, flash: %{}, __changed__: %{}},
        redirected: nil
      }

      {:noreply, opened_socket} = Show.handle_event("toggle_dropdown", %{}, socket)
      assert opened_socket.assigns.dropdown_open == true

      {:noreply, resolved_socket} =
        Show.handle_event("set_issue_state", %{"state" => "resolved"}, opened_socket)

      assert resolved_socket.assigns.issue.state == :resolved
      assert resolved_socket.assigns.dropdown_open == false
      assert resolved_socket.redirected == nil
      assert Phoenix.Flash.get(resolved_socket.assigns.flash, :info) == nil

      {:ok, _second_event} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2024-03-15 11:30:00Z],
          level: :error,
          kind: :message,
          reason: "Some error again"
        })

      assert Issues.get_issue(event.issue_id).state == :unresolved

      {:noreply, closed_socket} = Show.handle_event("close_dropdown", %{}, resolved_socket)

      assert closed_socket.assigns.dropdown_open == false
    end
  end

  describe "mute issue" do
    test "mutes the issue until today's date plus the given duration, and closes the dropdown" do
      {:ok, %{event: event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2024-03-15 10:30:00Z],
          level: :error,
          kind: :message,
          reason: "Some error"
        })

      issue = Issues.get_issue(event.issue_id)

      socket = %Phoenix.LiveView.Socket{
        assigns: %{
          issue: issue,
          mute_dropdown_open: true,
          mute_custom_open: true,
          flash: %{},
          __changed__: %{}
        },
        redirected: nil
      }

      now = DateTime.utc_now() |> DateTime.truncate(:second)
      expected_muted_until = DateTime.add(now, 3 * 24 * 60 * 60, :second)

      {:noreply, updated_socket} =
        Show.handle_event("mute_issue", %{"amount" => "3", "unit" => "days"}, socket)

      assert DateTime.truncate(updated_socket.assigns.issue.muted_until, :second) ==
               expected_muted_until

      assert updated_socket.assigns.mute_dropdown_open == false
      assert updated_socket.assigns.mute_custom_open == false
      assert Issues.get_issue(event.issue_id).muted_until != nil
    end

    test "shows an error flash and leaves the issue unmuted when the duration is invalid" do
      {:ok, %{event: event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2024-03-15 10:30:00Z],
          level: :error,
          kind: :message,
          reason: "Some error"
        })

      issue = Issues.get_issue(event.issue_id)

      socket = %Phoenix.LiveView.Socket{
        assigns: %{
          issue: issue,
          mute_dropdown_open: true,
          mute_custom_open: true,
          flash: %{},
          __changed__: %{}
        },
        redirected: nil
      }

      {:noreply, updated_socket} =
        Show.handle_event("mute_issue", %{"amount" => ".", "unit" => "minutes"}, socket)

      assert Phoenix.Flash.get(updated_socket.assigns.flash, :error) == "Enter a valid duration"
      assert updated_socket.assigns.issue.muted_until == nil
      assert Issues.get_issue(event.issue_id).muted_until == nil
    end

    test "unmutes the issue and closes the dropdown" do
      {:ok, %{event: event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2024-03-15 10:30:00Z],
          level: :error,
          kind: :message,
          reason: "Some error"
        })

      issue = Issues.get_issue(event.issue_id)
      muted_until = DateTime.add(DateTime.utc_now(), 3600, :second)
      {:ok, muted_issue} = Issues.update_issue(issue, %{muted_until: muted_until})

      socket = %Phoenix.LiveView.Socket{
        assigns: %{issue: muted_issue, mute_dropdown_open: true, flash: %{}, __changed__: %{}},
        redirected: nil
      }

      {:noreply, updated_socket} = Show.handle_event("unmute_issue", %{}, socket)

      assert updated_socket.assigns.issue.muted_until == nil
      assert updated_socket.assigns.mute_dropdown_open == false
      assert Issues.get_issue(event.issue_id).muted_until == nil
    end
  end

  describe "issue not found" do
    test "redirects to list page with error flash when issue does not exist" do
      socket = %Phoenix.LiveView.Socket{
        assigns: %{flash: %{}, __changed__: %{}},
        redirected: nil
      }

      {:ok, updated_socket} =
        Show.mount(%{"id" => UUIDv7.generate()}, %{"base_path" => "/tower"}, socket)

      assert updated_socket.redirected == {:live, :redirect, %{to: "/tower/issues", kind: :push}}
      assert updated_socket.assigns.flash["error"] == "Issue not found"
    end
  end
end
