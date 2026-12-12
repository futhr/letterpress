defmodule Letterpress.ConformanceTest do
  @moduledoc false

  use ExUnit.Case, async: false

  @fixtures Path.expand("../../conformance/fixtures.json", __DIR__)

  test "the backend consumes the shared analysis conformance corpus" do
    fixtures =
      @fixtures
      |> File.read!()
      |> Jason.decode!()

    assert fixtures["version"] == 1

    assert [_ | _] = fixtures["analysis"]

    for fixture <- fixtures["analysis"] do
      errors = analyze_errors(fixture)
      codes = Enum.map(errors, & &1.code)
      assert_server_range(fixture, errors)

      assert Enum.all?(fixture["backend_codes"], &(&1 in codes)),
             "#{fixture["name"]}: expected #{inspect(fixture["backend_codes"])}, got #{inspect(codes)}"

      if fixture["backend_codes"] == [] do
        assert codes == [], "#{fixture["name"]}: expected no errors, got #{inspect(codes)}"
      end
    end
  end

  defp analyze_errors(fixture) do
    result =
      Letterpress.analyze(fixture["profile"], fixture["source"], fixture["schema"],
        document_version: 12
      )

    case result do
      {:ok, _, diagnostics} ->
        refute Enum.any?(diagnostics, &(&1.severity == :error))
        []

      {:error, diagnostics} ->
        errors = Enum.filter(diagnostics, &(&1.severity == :error))
        assert errors != []
        errors
    end
  end

  defp assert_server_range(%{"server_range" => expected, "source" => source}, errors) do
    assert [diagnostic] = errors
    assert Letterpress.Diagnostic.to_map(diagnostic)["range"] == expected
    assert diagnostic.document_version == 12
    assert diagnostic.source_hash == Base.encode16(:crypto.hash(:sha256, source), case: :lower)
  end

  defp assert_server_range(_, _), do: :ok
end
