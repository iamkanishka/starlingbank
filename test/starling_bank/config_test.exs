defmodule StarlingBank.ConfigTest do
  use ExUnit.Case, async: true

  alias StarlingBank.Config

  test "new/1 defaults to the sandbox base URL" do
    config = Config.new(access_token: "abc")
    assert config.environment == :sandbox
    assert config.base_url == "https://api-sandbox.starlingbank.com"
  end

  test "new/1 resolves the production base URL" do
    config = Config.new(access_token: "abc", environment: :production)
    assert config.base_url == "https://api.starlingbank.com"
  end

  test "new/1 allows an explicit base_url override" do
    config = Config.new(base_url: "http://localhost:4000")
    assert config.base_url == "http://localhost:4000"
  end

  test "new/1 resolves {:system, var} access tokens" do
    System.put_env("STARLING_BANK_TEST_TOKEN", "from-env")
    config = Config.new(access_token: {:system, "STARLING_BANK_TEST_TOKEN"})
    assert config.access_token == "from-env"
  after
    System.delete_env("STARLING_BANK_TEST_TOKEN")
  end
end
