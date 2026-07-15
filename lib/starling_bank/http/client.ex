defmodule StarlingBank.HTTP.Client do
  @moduledoc """
  Thin, instrumented HTTP wrapper used by every resource module.

  Responsibilities:

    * Bearer token authentication
    * Base URL / environment (production vs sandbox) resolution
    * JSON encode/decode (via `Jason`), with passthrough for binary
      (non-JSON) responses such as statements and receipt attachments
    * Exponential backoff retry on network errors and `429`/`5xx` responses
    * `:telemetry` instrumentation (`[:starling_bank, :request, :start | :stop | :exception]`)
    * Normalizing all failures into `StarlingBank.Error`

  The actual socket work is delegated to a `StarlingBank.HTTP.Transport`
  implementation (`config.transport`), which defaults to a zero-dependency
  `:httpc`-based transport but can be swapped out (e.g. in tests).
  """

  alias StarlingBank.{Config, Error}

  @type method :: :get | :post | :put | :patch | :delete
  @type result :: {:ok, map() | list() | binary() | nil} | {:error, Error.t()}

  @spec request(Config.t(), method(), String.t(), keyword()) :: result()
  def request(%Config{} = config, method, path, opts \\ []) do
    json_body = Keyword.get(opts, :json)
    query = Keyword.get(opts, :query, [])

    url = build_url(config.base_url, path, query)
    headers = headers(config)
    body = encode_body(json_body)

    metadata = %{method: method, path: path, environment: config.environment}
    start_time = System.monotonic_time()

    :telemetry.execute(
      [:starling_bank, :request, :start],
      %{system_time: System.system_time()},
      metadata
    )

    result = do_request_with_retry(config, method, url, headers, body, 1)

    duration = System.monotonic_time() - start_time

    case result do
      {:ok, _} ->
        :telemetry.execute([:starling_bank, :request, :stop], %{duration: duration}, metadata)

      {:error, error} ->
        :telemetry.execute(
          [:starling_bank, :request, :exception],
          %{duration: duration},
          Map.put(metadata, :error, error)
        )
    end

    result
  end

  defp build_url(base_url, path, []), do: base_url <> path

  defp build_url(base_url, path, query) do
    base_url <> path <> "?" <> URI.encode_query(query)
  end

  defp headers(%Config{} = config) do
    [
      {"authorization", "Bearer #{config.access_token}"},
      {"accept", "application/json"},
      {"user-agent", config.user_agent}
    ]
  end

  defp encode_body(nil), do: nil
  defp encode_body(json), do: Jason.encode!(json)

  defp do_request_with_retry(config, method, url, headers, body, attempt) do
    max_attempts = Keyword.get(config.retry, :max_attempts, 3)

    transport_opts = [
      receive_timeout: config.receive_timeout,
      connect_timeout: config.connect_timeout
    ]

    case config.transport.request(method, url, headers, body, transport_opts) do
      {:ok, {status, _resp_headers, resp_body}} when status in 200..299 ->
        {:ok, decode_success(resp_body)}

      {:ok, {status, _resp_headers, _resp_body}}
      when status in [429, 500, 502, 503, 504] and attempt < max_attempts ->
        backoff(config.retry, attempt)
        do_request_with_retry(config, method, url, headers, body, attempt + 1)

      {:ok, {status, resp_headers, resp_body}} ->
        {:error,
         Error.from_response(status, decode_body(resp_body), normalize_headers(resp_headers))}

      {:error, _reason} when attempt < max_attempts ->
        backoff(config.retry, attempt)
        do_request_with_retry(config, method, url, headers, body, attempt + 1)

      {:error, reason} ->
        {:error, Error.network_error(reason)}
    end
  rescue
    e -> {:error, Error.decode_error(e)}
  end

  defp decode_success(""), do: nil
  defp decode_success(nil), do: nil

  defp decode_success(body) when is_binary(body) do
    case Jason.decode(body) do
      {:ok, decoded} -> decoded
      {:error, _} -> body
    end
  end

  defp decode_body(body) when is_binary(body) do
    case Jason.decode(body) do
      {:ok, decoded} -> decoded
      {:error, _} -> %{"raw" => body}
    end
  end

  defp decode_body(body), do: body

  defp normalize_headers(headers) do
    Map.new(headers, fn {k, v} -> {String.downcase(to_string(k)), to_string(v)} end)
  end

  defp backoff(retry_opts, attempt) do
    base = Keyword.get(retry_opts, :base_delay_ms, 250)
    max = Keyword.get(retry_opts, :max_delay_ms, 4_000)
    jitter = :rand.uniform(50)
    delay = min(base * Integer.pow(2, attempt - 1) + jitter, max)
    Process.sleep(delay)
  end
end
