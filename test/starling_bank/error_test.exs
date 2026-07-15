defmodule StarlingBank.ErrorTest do
  use ExUnit.Case, async: true

  alias StarlingBank.Error

  test "from_response/3 parses insufficient_scope" do
    error =
      Error.from_response(403, %{
        "error" => "insufficient_scope",
        "error_description" => "need more"
      })

    assert error.reason == :insufficient_scope
    assert error.message == "need more"
  end

  test "from_response/3 falls back to default message" do
    error = Error.from_response(500, %{})
    assert error.reason == :server_error
    assert error.message == "Server error"
  end

  test "network_error/1 wraps the reason" do
    error = Error.network_error(:timeout)
    assert error.reason == :network_error
  end

  test "message/1 returns the human-readable message" do
    error = Error.from_response(404, %{"errors" => [%{"message" => "not found"}]})
    assert Exception.message(error) == "not found"
  end
end
