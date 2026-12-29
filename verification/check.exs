defmodule EscapeProof do
  @moduledoc false

  alias Letterpress.Renderer.Filters

  @theorem "Escape.roundTrip"
  @axioms ["propext", "Classical.choice", "Quot.sound"]

  def run do
    temp = Path.join(System.tmp_dir!(), "escape-proof-#{System.pid()}")
    File.mkdir!(temp)

    try do
      "Lean (version 4.36.0," <> _ = command("lean", ["--version"])
      object = Path.join(temp, "Escape.olean")
      log = command("lean", ["-DwarningAsError=true", "-o", object, "--run", "Escape.lean"])
      [used | rows] = String.split(log, "\n", trim: true)
      expected = "'#{@theorem}' depends on axioms: [#{Enum.join(@axioms, ", ")}]"
      ^expected = used
      IO.puts(used)
      compare(rows)
      recheck(temp)
    after
      File.rm_rf!(temp)
    end
  end

  defp compare(rows) do
    [text, attribute] = Enum.chunk_every(rows, 256)

    for {context, table} <- [{"html_text", text}, {"html_attribute", attribute}] do
      256 = length(table)
      bytes = List.to_tuple(Enum.map(table, &(&1 |> JSON.decode!() |> :erlang.list_to_binary())))

      for x <- 0..255 do
        assert_escape(context, <<x>>, elem(bytes, x))

        for y <- 0..255 do
          assert_escape(context, <<x, y>>, elem(bytes, x) <> elem(bytes, y))
        end
      end

      for n <- [126, 127, 128, 129, 99_998], x <- 0..255 do
        prefix = :binary.copy("a", n)
        assert_escape(context, prefix <> <<x>>, prefix <> elem(bytes, x))
      end

      for padding <- [0, 128, 16_383, 16_384, 16_385], count <- [6, 8, 11, 128] do
        prefix = :binary.copy("x", padding)
        block = :binary.copy("&", count) <> for n <- 0..255, into: "", do: <<n>>
        value = :binary.copy(block, 200)
        reference = for <<byte <- value>>, into: "", do: elem(bytes, byte)
        assert_escape(context, prefix <> value, prefix <> reference)
      end

      IO.puts("#{context} matched Lean on single bytes, pairs and long inputs")
    end
  end

  defp assert_escape(context, input, expected) do
    {:ok, ^expected} = Filters.escape(input, context)
  end

  defp recheck(temp) do
    file = Path.join(temp, "escape.ndjson")
    export = command("leanexport", ["Escape", "--", @theorem], env: [{"LEAN_PATH", temp}])
    File.write!(file, export)

    settings = Path.join(temp, "nanoda.json")

    File.write!(
      settings,
      JSON.encode!(%{
        use_stdin: false,
        export_file_path: file,
        permitted_axioms: @axioms,
        unpermitted_axiom_hard_error: true,
        num_threads: 2,
        nat_extension: true,
        string_extension: true
      })
    )

    for {name, args} <- [
          {"nanoda_bin", [settings]},
          {"leanchecker-paranoid", ["--silent", "--from-export", file]},
          {"lean4lean", ["--import", file]},
          {"con-leche", ["--verified", "--jobs=2", file]},
          {"con-ron", ["--verified", "--jobs=2", file]}
        ] do
      IO.puts("Checking #{@theorem} with #{name}")
      IO.write(command(name, args))
    end
  end

  defp command(tool, args, opts \\ []) do
    case System.cmd(tool, args, [cd: __DIR__] ++ opts) do
      {output, 0} -> output
      {output, status} -> raise "#{tool} exited with status #{status}\n#{output}"
    end
  end
end

EscapeProof.run()
