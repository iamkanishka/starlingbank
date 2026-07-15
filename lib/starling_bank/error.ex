defmodule StarlingBank.Error do
  @moduledoc """
  A normalized error struct returned by every `StarlingBank` function on failure.

  Starling's APIs return a few different error shapes depending on the
  failure type (OAuth errors, `{"errors": [...]}, {"success": false}`, plain
  HTTP errors, etc). This struct normalizes all of them.
  """

  @type reason ::
          :unauthorized
          | :forbidden
          | :insufficient_scope
          | :not_found
          | :bad_request
          | :rate_limited
          | :server_error
          | :network_error
          | :decode_error
          | :unknown

  @type t :: %__MODULE__{
          reason: reason(),
          message: String.t(),
          status: pos_integer() | nil,
          details: term(),
          request_id: String.t() | nil
        }

  defexception [:reason, :message, :status, :details, :request_id]

  @impl true
  def message(%__MODULE__{message: message}), do: message

  @doc false
  @spec from_response(integer(), term(), map()) :: t()
  def from_response(status, body, headers \\ %{}) do
    request_id = headers["x-request-id"] || headers["x-correlation-id"]

    {reason, message, details} = parse_body(status, body)

    %__MODULE__{
      reason: reason,
      message: message,
      status: status,
      details: details,
      request_id: request_id
    }
  end

  @doc false
  @spec network_error(term()) :: t()
  def network_error(reason) do
    %__MODULE__{
      reason: :network_error,
      message: "Network error while calling Starling API: #{inspect(reason)}",
      details: reason
    }
  end

  @doc false
  @spec decode_error(term()) :: t()
  def decode_error(reason) do
    %__MODULE__{
      reason: :decode_error,
      message: "Could not decode Starling API response: #{inspect(reason)}",
      details: reason
    }
  end

  defp parse_body(401, body), do: {:unauthorized, extract_message(body, "Unauthorized"), body}

  defp parse_body(403, %{"error" => "insufficient_scope"} = body) do
    {:insufficient_scope, extract_message(body, "Insufficient OAuth scope"), body}
  end

  defp parse_body(403, body), do: {:forbidden, extract_message(body, "Forbidden"), body}
  defp parse_body(404, body), do: {:not_found, extract_message(body, "Not found"), body}
  defp parse_body(400, body), do: {:bad_request, extract_message(body, "Bad request"), body}
  defp parse_body(429, body), do: {:rate_limited, extract_message(body, "Rate limited"), body}

  defp parse_body(status, body) when status >= 500,
    do: {:server_error, extract_message(body, "Server error"), body}

  defp parse_body(_status, body), do: {:unknown, extract_message(body, "Unknown error"), body}

  defp extract_message(%{"error_description" => msg}, _default), do: msg
  defp extract_message(%{"errors" => [%{"message" => msg} | _]}, _default), do: msg
  defp extract_message(%{"error" => msg}, _default) when is_binary(msg), do: msg
  defp extract_message(_body, default), do: default
end
