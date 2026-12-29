defmodule Letterpress.Renderer.HTMLTest do
  @moduledoc false

  use ExUnit.Case, async: false

  import Letterpress.Test.Fixtures

  @schema %{
    "version" => 1,
    "variables" => %{"word" => %{"type" => "string", "context" => "text"}}
  }
  @parts ["", "é", "界", "🤝", "&lt;", "&amp;", "&#39;", "<", ">", "\"", "'", "a\nb"]

  test "one text variable keeps its value and its neighbors in three output positions" do
    source = ~s(<p title='s{{ word }}'><strong title="d{{ word }}">b{{ word }}</strong>!</p>)
    {:ok, artifact, []} = Letterpress.compile("html/liquid@1", source, @schema)
    {:ok, stored} = Letterpress.encode_artifact(artifact)
    {:ok, decoded} = Letterpress.decode_artifact(stored)

    for left <- @parts, right <- @parts do
      word = left <> right
      assert {:ok, %{html: html}} = Letterpress.render(decoded, %{"word" => word})

      assert LazyHTML.to_tree(LazyHTML.from_fragment(html)) == [
               {"p", [{"title", "s" <> word}],
                [{"strong", [{"title", "d" <> word}], ["b" <> word]}, "!"]}
             ]
    end
  end

  test "the bundled worker inlines child selectors before rendering escaped text" do
    source = """
    <mjml>
      <mj-head>
        <mj-style inline="inline">.greeting > div { color: #123456 !important; }</mj-style>
      </mj-head>
      <mj-body><mj-section><mj-column>
        <mj-text css-class="greeting">Hello {{ word }}</mj-text>
      </mj-column></mj-section></mj-body>
    </mjml>
    """

    {:ok, artifact, []} = Letterpress.compile("email/mjml-liquid@1", source, @schema)
    {:ok, %{html: html}} = Letterpress.render(artifact, %{"word" => "Paul & René"})
    greeting = LazyHTML.query(LazyHTML.from_document(html), ".greeting > div")
    assert [style] = LazyHTML.attribute(greeting, "style")
    assert style =~ "color: #123456;"
    assert LazyHTML.text(greeting) == "Hello Paul & René"
  end

  test "the title survives MJML duplication and a URL stays in its link" do
    {:ok, artifact, []} =
      Letterpress.compile(
        "email/mjml-liquid@1",
        email_source(),
        email_schema(),
        email_compile_options()
      )

    for word <- @parts do
      title = "News " <> word <> " O'Neil & \"company\""
      values = Map.put(email_values(), "title", title)

      assert {:ok, %{html: html, subject: subject, text: text}} =
               Letterpress.render(artifact, values)

      tree = LazyHTML.from_document(html)
      assert LazyHTML.to_tree(LazyHTML.query(tree, "title")) == [{"title", [], [title]}]
      assert LazyHTML.attribute(LazyHTML.query(tree, "[aria-label]"), "aria-label") == [title]
      assert LazyHTML.attribute(LazyHTML.query(tree, "a"), "href") == [values["action_url"]]
      assert subject == "Notice for Ada <Lovelace>"
      assert text == "Hello Ada <Lovelace>. Open " <> values["action_url"]
    end
  end

  test "a long plain prefix followed by quotes fits the ordinary render heap" do
    source = ~s(<p title='{{ word }}'>ok</p>)
    {:ok, artifact, []} = Letterpress.compile("html/liquid@1", source, @schema)

    for prefix <- [0, 128, 16_383, 16_384, 16_385] do
      start = :binary.copy("a", prefix)
      quotes = 100_000 - prefix
      word = start <> :binary.copy("\"", quotes)
      expected = "<p title='" <> start <> :binary.copy("&quot;", quotes) <> "'>ok</p>"

      assert {:ok, %{html: ^expected}} = Letterpress.render(artifact, %{"word" => word})
    end
  end

  test "the byte limit includes markup, multibyte text and expanded entities" do
    {:ok, artifact, []} = Letterpress.compile("html/liquid@1", "<p>{{ word }}</p>", @schema)
    values = %{"word" => "🌗&"}
    expected = "<p>🌗&amp;</p>"
    size = byte_size(expected)

    assert {:ok, %{html: ^expected}} =
             Letterpress.render(artifact, values, max_output_bytes: size)

    assert {:error, [%{code: "LP_RENDER_OUTPUT_LIMIT"}]} =
             Letterpress.render(artifact, values, max_output_bytes: size - 1)
  end

  test "a final text overflow discards the subject and HTML" do
    options = Keyword.put(email_compile_options(), :text, "{{ user.name }}{{ user.name }}")

    {:ok, artifact, []} =
      Letterpress.compile("email/mjml-liquid@1", email_source(), email_schema(), options)

    values = %{
      email_values()
      | "show_message" => false,
        "user" => %{"name" => String.duplicate("é", 5_000)}
    }

    assert {:ok, %{text: text, html: html}} =
             Letterpress.render(artifact, values,
               subject_max_bytes: 20_000,
               max_output_bytes: 20_000
             )

    assert byte_size(text) == 20_000
    assert byte_size(html) < 20_000

    assert {:error, [%{code: "LP_RENDER_OUTPUT_LIMIT"}]} =
             Letterpress.render(artifact, values,
               subject_max_bytes: 20_000,
               max_output_bytes: 19_999
             )
  end
end
