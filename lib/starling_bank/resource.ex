defmodule StarlingBank.Resource do
  @moduledoc """
  Shared behaviour implemented by every resource struct in `StarlingBank.Resources.*`.

  Each resource module defines a typed struct mirroring the relevant Starling
  JSON object, and a `cast/1` function that converts a raw decoded JSON map
  (with camelCase string keys, as Starling returns them) into that struct
  (with idiomatic snake_case atom keys).
  """

  @callback cast(map()) :: struct()

  @doc """
  Helper used by resource modules to camelCase-key-fetch and snake_case-assign
  in one step, e.g. `field(map, :account_uid, "accountUid")`.
  """
  @spec field(map(), String.t(), term()) :: term()
  def field(map, json_key, default \\ nil) when is_map(map) do
    Map.get(map, json_key, default)
  end

  @doc "Casts an ISO8601 date-time string to a `DateTime`, tolerating nil/invalid input."
  @spec cast_datetime(String.t() | nil) :: DateTime.t() | nil
  def cast_datetime(nil), do: nil

  def cast_datetime(value) when is_binary(value) do
    case DateTime.from_iso8601(value) do
      {:ok, dt, _offset} -> dt
      {:error, _} -> nil
    end
  end

  @doc "Casts a list of raw maps using the given resource module's `cast/1`."
  @spec cast_list(list(map()) | nil, module()) :: list(struct())
  def cast_list(nil, _module), do: []
  def cast_list(list, module) when is_list(list), do: Enum.map(list, &module.cast/1)
end
