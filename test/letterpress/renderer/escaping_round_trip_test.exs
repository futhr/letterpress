defmodule Letterpress.Renderer.EscapingRoundTripTest do
  @moduledoc false

  use ExUnit.Case, async: true

  alias Letterpress.Renderer.Filters

  test "text and attribute escaping preserve literal entities through exactly one decode" do
    for a <- ["", "é", "界", "🤝", "&lt;", "&amp;", "<", ">", "\"", "'"],
        b <- ["", "&", "<", ">", "\"", "'", "&#39;", "&amp;"],
        kind <- ["html_text", "html_attribute"] do
      original = a <> b
      assert {:ok, encoded} = Filters.escape(original, kind)
      refute String.contains?(encoded, "<")
      if kind == "html_attribute", do: refute(String.contains?(encoded, "\""))

      decoded =
        Enum.reduce(
          [{"&quot;", "\""}, {"&#39;", "'"}, {"&lt;", "<"}, {"&gt;", ">"}, {"&amp;", "&"}],
          encoded,
          fn {from, to}, text -> String.replace(text, from, to) end
        )

      assert decoded == original
    end
  end
end
