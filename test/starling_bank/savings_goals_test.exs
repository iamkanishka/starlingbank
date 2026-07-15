defmodule StarlingBank.SavingsGoalsTest do
  use ExUnit.Case, async: true

  alias StarlingBank.{Client, SavingsGoals}
  alias StarlingBank.Test.FakeTransport

  setup do
    client =
      Client.new(
        access_token: "tok",
        base_url: "https://example.invalid",
        transport: FakeTransport
      )

    {:ok, client: client}
  end

  test "list/2 casts nested money fields", %{client: client} do
    body =
      Jason.encode!(%{
        "savingsGoalList" => [
          %{
            "savingsGoalUid" => "goal-1",
            "name" => "Holiday",
            "target" => %{"currency" => "GBP", "minorUnits" => 100_000},
            "totalSaved" => %{"currency" => "GBP", "minorUnits" => 5_000},
            "savedPercentage" => 5,
            "state" => "ACTIVE"
          }
        ]
      })

    FakeTransport.stub(:get, "/api/v2/account/acc-1/savings-goals", 200, [], body)

    assert {:ok, [goal]} = SavingsGoals.list("acc-1", client)
    assert goal.savings_goal_uid == "goal-1"
    assert goal.target_minor_units == 100_000
    assert goal.total_saved_minor_units == 5_000
  end
end
