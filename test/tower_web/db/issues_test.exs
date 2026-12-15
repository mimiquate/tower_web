defmodule TowerWeb.DB.IssuesTest do
  use TowerWeb.DB.DataCase, async: false

  alias TowerWeb.DB.Events
  alias TowerWeb.DB.Issue
  alias TowerWeb.DB.Issues

  describe "list_issues/1" do
    test "lists distinct issues grouped by similarity_id" do
      {:ok, %{event: event_a1}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 10:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "first occurrence of error A"}
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "second occurrence of error A"}
        })

      {:ok, %{event: event_b}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: ~U[2026-05-08 11:00:00.000000Z],
          level: :warning,
          kind: :error,
          reason: %ArgumentError{message: "error B"}
        })

      issues = Issues.list_issues()

      assert length(issues) == 2

      issue_a = Enum.find(issues, &(&1.id == event_a1.issue_id))
      issue_b = Enum.find(issues, &(&1.id == event_b.issue_id))

      assert issue_a.count_events == 2
      assert issue_a.first_event.datetime == ~U[2026-05-08 10:00:00.000000Z]
      assert issue_a.last_event.datetime == ~U[2026-05-08 12:00:00.000000Z]
      assert issue_a.last_event.normalized_reason =~ "second occurrence of error A"

      assert issue_b.count_events == 1
      assert issue_b.first_event.datetime == ~U[2026-05-08 11:00:00.000000Z]
      assert issue_b.last_event.datetime == ~U[2026-05-08 11:00:00.000000Z]
      assert issue_b.last_event.normalized_reason =~ "error B"
    end

    test "returns all issues without filters and only matching ones with a search filter" do
      {:ok, %{event: event_a}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 10:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "Database connection failed"}
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: ~U[2026-05-08 11:00:00.000000Z],
          level: :warning,
          kind: :message,
          reason: "Memory usage high"
        })

      assert length(Issues.list_issues()) == 2

      issues = Issues.list_issues(filters: [search: "database"])

      assert length(issues) == 1
      assert hd(issues).id == event_a.issue_id
    end

    test "paginates results with limit and offset" do
      {:ok, %{event: event_a}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 10:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "error A"}
        })

      {:ok, %{event: event_b}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: ~U[2026-05-08 11:00:00.000000Z],
          level: :warning,
          kind: :error,
          reason: %ArgumentError{message: "error B"}
        })

      {:ok, %{event: event_c}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 3,
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %ArithmeticError{message: "error C"}
        })

      page_1 = Issues.list_issues(limit: 2, offset: 0)
      page_2 = Issues.list_issues(limit: 2, offset: 2)

      assert Enum.map(page_1, & &1.id) == [event_c.issue_id, event_b.issue_id]
      assert Enum.map(page_2, & &1.id) == [event_a.issue_id]
    end

    test "orders issues by last_seen descending" do
      {:ok, %{event: event_a}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 10:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "error A"}
        })

      {:ok, %{event: event_b}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :warning,
          kind: :error,
          reason: %ArgumentError{message: "error B"}
        })

      {:ok, %{event: event_c}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 3,
          datetime: ~U[2026-05-08 11:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %ArithmeticError{message: "error C"}
        })

      issues = Issues.list_issues()

      assert Enum.map(issues, & &1.id) == [event_b.issue_id, event_c.issue_id, event_a.issue_id]
    end

    test "count_events, first_seen and last_seen are not scoped to the datetime_range filter" do
      now = DateTime.utc_now() |> DateTime.truncate(:microsecond)
      outside_window = DateTime.add(now, -10, :day)
      another_outside_window = DateTime.add(now, -5, :day)
      inside_window = DateTime.add(now, -1, :hour)

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: outside_window,
          level: :error,
          kind: :message,
          reason: "Older occurrence outside the filtered window"
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: another_outside_window,
          level: :error,
          kind: :message,
          reason: "Another occurrence outside the filtered window"
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: inside_window,
          level: :error,
          kind: :message,
          reason: "Recent occurrence inside the filtered window"
        })

      datetime_range = {DateTime.add(now, -2, :hour), now}

      [issue] = Issues.list_issues(filters: [datetime_range: datetime_range])

      assert issue.count_events == 3
      assert issue.first_event.datetime == outside_window
      assert issue.last_event.datetime == inside_window
      assert issue.last_event.normalized_reason == "Recent occurrence inside the filtered window"
    end
  end

  describe "get_issue/2" do
    test "returns the issue matching the given id" do
      {:ok, %{event: event_a1}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 10:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "first occurrence of error A"}
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "second occurrence of error A"}
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: ~U[2026-05-08 11:00:00.000000Z],
          level: :warning,
          kind: :error,
          reason: %ArgumentError{message: "error B"}
        })

      issue = Issues.get_issue(event_a1.issue_id)

      assert issue.id == event_a1.issue_id
      assert issue.count_events == 2
      assert issue.last_event.normalized_reason =~ "second occurrence of error A"
    end
  end

  describe "count_issues/1" do
    test "counts distinct similarity_ids, not total events, and respects filters" do
      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 10:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "first occurrence of error A"}
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 11:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "second occurrence of error A"}
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :warning,
          kind: :error,
          reason: %ArgumentError{message: "error B"}
        })

      assert Issues.count_issues() == 2
      assert Issues.count_issues(filters: [level: :warning]) == 1
    end
  end

  describe "delete_issues_and_events/2" do
    test "deletes all events for the given similarity_id and returns the count" do
      {:ok, %{event: event_a1}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 10:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "first occurrence of error A"}
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 11:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "second occurrence of error A"}
        })

      {:ok, %{event: kept_event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :warning,
          kind: :error,
          reason: %ArgumentError{message: "error B"}
        })

      assert Issues.delete_issues_and_events([event_a1.issue_id]) == {:ok, {2, nil}}

      remaining_ids = Events.list_events() |> Enum.map(& &1.id)
      assert remaining_ids == [kept_event.id]

      assert Issues.get_issue(event_a1.issue_id) == nil
      assert Issues.get_issue(kept_event.issue_id) != nil
    end
  end

  describe "merge_issues/3" do
    test "merges two issues into one, leaving the third issue untouched" do
      {:ok, %{event: target_event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 10:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "target issue event"}
        })

      {:ok, %{event: source_event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: ~U[2026-05-08 11:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %ArithmeticError{message: "source issue event"}
        })

      {:ok, %{event: untouched_event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 3,
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :warning,
          kind: :error,
          reason: %ArgumentError{message: "untouched issue event"}
        })

      assert Issues.merge_issues(target_event.issue_id, [source_event.issue_id]) == {1, nil}

      events = Events.list_events() |> Map.new(&{&1.id, &1})

      assert events[target_event.id].issue_id == target_event.issue_id
      assert events[source_event.id].issue_id == target_event.issue_id
      assert events[untouched_event.id].issue_id == untouched_event.issue_id

      assert Issues.get_issue(target_event.issue_id) != nil
      assert Issues.get_issue(source_event.issue_id) == nil
      assert Issues.get_issue(untouched_event.issue_id) != nil

      assert TowerWeb.DB.TestRepo.get(Issue, source_event.issue_id) == nil
      assert TowerWeb.DB.TestRepo.get(Issue, target_event.issue_id) != nil
    end

    test "resets reopened to false on events moved into the target issue" do
      {:ok, %{event: target_event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 10:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "target issue event"}
        })

      {:ok, %{event: source_event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: ~U[2026-05-08 11:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %ArithmeticError{message: "source issue event"}
        })

      {:ok, _} = Issues.update_issue(Issues.get_issue(source_event.issue_id), %{state: :resolved})

      {:ok, %{event: reopening_event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 2,
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %ArithmeticError{message: "reopening source issue event"}
        })

      assert reopening_event.issue_reopened == true

      assert Issues.merge_issues(target_event.issue_id, [source_event.issue_id]) == {2, nil}

      events = Events.list_events() |> Map.new(&{&1.id, &1})

      assert events[reopening_event.id].issue_reopened == false
    end
  end

  describe "find_or_create_issue/2 (via Events.create_event_for_issue/2)" do
    test "creates the issue on the first event for a similarity_id" do
      {:ok, %{event: event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "first occurrence"}
        })

      issue = Issues.get_issue(event.issue_id)

      assert issue.count_events == 1
      assert issue.first_event.datetime == ~U[2026-05-08 12:00:00.000000Z]
      assert issue.last_event.datetime == ~U[2026-05-08 12:00:00.000000Z]
      assert issue.last_event.level == :error
      assert issue.last_event.normalized_reason =~ "first occurrence"
      assert issue.state == :unresolved
    end

    test "forces state back to :unresolved when a new occurrence lands on a resolved issue" do
      {:ok, %{event: event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "first occurrence"}
        })

      issue = Issues.get_issue(event.issue_id)
      {:ok, resolved_issue} = Issues.update_issue(issue, %{state: :resolved})
      assert resolved_issue.state == :resolved

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 13:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "second occurrence"}
        })

      assert Issues.get_issue(event.issue_id).state == :unresolved
    end

    test "when a similarity_id's events are split across two issues, a new occurrence joins whichever issue has the most recent one" do
      {:ok, %{event: older_event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 5,
          datetime: ~U[2026-05-08 10:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "older occurrence"}
        })

      {:ok, %{event: newer_event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 5,
          datetime: ~U[2026-05-08 11:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "newer occurrence"}
        })

      original_issue_id = newer_event.issue_id

      # Split older_event out into a brand-new issue, leaving newer_event behind.
      assert Events.unmerge_events([older_event.id]) == {1, nil}

      {:ok, %{event: latest_event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 5,
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "latest occurrence"}
        })

      assert latest_event.issue_id == original_issue_id
    end

    test "increments count_events and extends first_seen/last_seen, with level/normalized_reason/stacktrace reflecting the event with the most recent datetime" do
      {:ok, %{event: event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %ArgumentError{message: "first occurrence"}
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 14:00:00.000000Z],
          level: :warning,
          kind: :error,
          reason: %ArgumentError{message: "later occurrence"}
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 10:00:00.000000Z],
          level: :warning,
          kind: :error,
          reason: %ArgumentError{message: "backfilled earlier occurrence"}
        })

      {:ok, _} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          similarity_id: 1,
          datetime: ~U[2026-05-08 13:00:00.000000Z],
          level: :warning,
          kind: :error,
          reason: %ArgumentError{message: "occurrence within the existing range"}
        })

      issue = Issues.get_issue(event.issue_id)

      assert issue.count_events == 4
      assert issue.first_event.datetime == ~U[2026-05-08 10:00:00.000000Z]
      assert issue.last_event.datetime == ~U[2026-05-08 14:00:00.000000Z]
      assert issue.last_event.level == :warning
      assert issue.last_event.normalized_reason =~ "later occurrence"
    end
  end

  describe "issue_muted?/1" do
    test "returns false when no issue exists yet for the event's similarity group" do
      refute Issues.issue_muted?(tower_event(reason: %RuntimeError{message: "never seen before"}))
    end

    test "returns false when the issue exists but isn't muted" do
      {:ok, %{event: event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "occurrence"}
        })

      issue = Issues.get_issue(event.issue_id)
      expired_muted_until = DateTime.add(DateTime.utc_now(), -30, :day)
      {:ok, _} = Issues.update_issue(issue, %{muted_until: expired_muted_until})

      incoming_event = tower_event(reason: %RuntimeError{message: "another occurrence"})

      refute Issues.issue_muted?(incoming_event)
    end

    test "returns true when the issue's mute hasn't expired yet" do
      {:ok, %{event: event}} =
        Events.create_event_for_issue(%{
          id: UUIDv7.generate(),
          datetime: ~U[2026-05-08 12:00:00.000000Z],
          level: :error,
          kind: :error,
          reason: %RuntimeError{message: "occurrence"}
        })

      incoming_event = tower_event(reason: %RuntimeError{message: "another occurrence"})

      # muted_until is still nil at this point, so the issue isn't muted yet.
      refute Issues.issue_muted?(incoming_event)

      issue = Issues.get_issue(event.issue_id)
      active_muted_until = DateTime.add(DateTime.utc_now(), 30, :day)
      {:ok, _} = Issues.update_issue(issue, %{muted_until: active_muted_until})

      assert Issues.issue_muted?(incoming_event)
    end
  end

  defp tower_event(attrs) do
    struct!(
      %Tower.Event{
        id: UUIDv7.generate(),
        similarity_id: :rand.uniform(100_000),
        datetime: DateTime.utc_now(),
        level: :error,
        kind: :error,
        reason: %RuntimeError{message: "event"},
        stacktrace: nil,
        metadata: %{},
        log_event: nil,
        plug_conn: nil,
        by: nil
      },
      attrs
    )
  end
end
