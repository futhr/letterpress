defmodule Letterpress.Renderer.Filters do
  @moduledoc """
  Implements the compiler-reserved final output-context filter.

  The trusted compiler appends this filter after every delivery expression.
  User source cannot name it directly. It escapes or validates the final value
  after ordinary Liquid filters have run, which prevents a preceding filter
  from bypassing the context selected during compilation.

  This module is part of the renderer implementation. Template authors should
  declare the correct variable context instead of calling it.

  ## Examples

      iex> Letterpress.Renderer.Filters.escape("<Ada & Grace>", "html_text")
      {:ok, "&lt;Ada &amp; Grace&gt;"}

      iex> Letterpress.Renderer.Filters.escape("javascript:alert(1)", "url")
      :error
  """

  @default_allowed_url_schemes ~w(http https mailto tel cid)
  @default_subject_max_bytes 998

  @doc """
  Implements the custom-filter callback expected by `Solid.render/3`.

  Only the compiler-reserved `"letterpress_escape"` filter and its two
  arguments are accepted.
  """
  @spec apply(String.t(), list()) :: {:ok, String.t()} | :error
  def apply("letterpress_escape", [value, context]) when is_binary(context) do
    escape(value, context)
  end

  def apply(_, _), do: :error

  @doc """
  Escapes or validates a value for a compiler-proven context.

  HTML text and attribute contexts are escaped. Subjects reject CR, LF, NUL,
  and oversized output. URLs reject control characters, protocol-relative
  values, and absolute schemes outside the render call's allowlist.

  ## Example

      iex> Letterpress.Renderer.Filters.escape("https://example.test/?a=1&b=2", "url")
      {:ok, "https://example.test/?a=1&amp;b=2"}
  """
  @spec escape(term(), String.t()) :: {:ok, String.t()} | :error
  def escape(value, "html_text"), do: {:ok, html_escape(to_text(value), false)}
  def escape(value, "html_attribute"), do: {:ok, html_escape(to_text(value), true)}
  def escape(value, "text"), do: safe_plain_text(value)
  def escape(value, "subject"), do: safe_subject(value)
  def escape(value, "url"), do: safe_url(value)
  def escape(value, "none"), do: safe_plain_text(value)
  def escape(_, _), do: :error

  defp safe_plain_text(value) do
    text = to_text(value)
    if String.contains?(text, <<0>>), do: :error, else: {:ok, text}
  end

  defp safe_subject(value) do
    text = to_text(value)
    max_bytes = Process.get(:letterpress_subject_max_bytes, @default_subject_max_bytes)

    if String.contains?(text, ["\r", "\n", <<0>>]) or byte_size(text) > max_bytes do
      :error
    else
      {:ok, text}
    end
  end

  defp safe_url(value) do
    text = to_text(value)

    if Letterpress.URL.safe?(text, allowed_url_schemes()),
      do: {:ok, html_escape(text, true)},
      else: :error
  end

  defp allowed_url_schemes do
    Process.get(:letterpress_allowed_url_schemes, @default_allowed_url_schemes)
  end

  # Binary searches are faster on long passages. The byte loop avoids
  # allocating a match list for every delimiter in punctuation-heavy text.
  @text_delimiters ["&", "<", ">"]
  @attribute_delimiters @text_delimiters ++ ["\"", "'"]
  @block_bytes 16_384
  @sample_bytes 128

  defp html_escape(value, attr) when byte_size(value) <= @sample_bytes,
    do: encode(value, attr, "")

  defp html_escape(value, attr) do
    delimiters = if attr, do: @attribute_delimiters, else: @text_delimiters

    if Enum.any?(delimiters, &String.contains?(value, &1)) do
      escape_blocks(value, attr, delimiters, "")
    else
      value
    end
  end

  # Bound the match lists even if a plain prefix is followed by all quotes.
  defp escape_blocks(<<>>, _, _, acc), do: acc

  defp escape_blocks(value, attr, delimiters, acc) do
    size = min(byte_size(value), @block_bytes)
    <<block::binary-size(^size), rest::binary>> = value
    escaped = escape_block(block, attr, delimiters)
    escape_blocks(rest, attr, delimiters, <<acc::binary, escaped::binary>>)
  end

  defp escape_block(block, attr, delimiters) do
    sample = binary_part(block, 0, min(byte_size(block), @sample_bytes))

    if byte_size(encode(sample, attr, "")) >= @sample_bytes + 32 do
      encode(block, attr, "")
    else
      # Ampersands come first so later entities survive unchanged.
      Enum.reduce(delimiters, block, fn char, acc ->
        String.replace(acc, char, encode(char, attr, ""))
      end)
    end
  end

  defp encode(<<>>, _, acc), do: acc
  defp encode(<<?&, rest::binary>>, attr, acc), do: encode(rest, attr, <<acc::binary, "&amp;">>)
  defp encode(<<?<, rest::binary>>, attr, acc), do: encode(rest, attr, <<acc::binary, "&lt;">>)
  defp encode(<<?>, rest::binary>>, attr, acc), do: encode(rest, attr, <<acc::binary, "&gt;">>)
  defp encode(<<?", rest::binary>>, true, acc), do: encode(rest, true, <<acc::binary, "&quot;">>)
  defp encode(<<?', rest::binary>>, true, acc), do: encode(rest, true, <<acc::binary, "&#39;">>)
  defp encode(<<byte, rest::binary>>, attr, acc), do: encode(rest, attr, <<acc::binary, byte>>)

  defp to_text(value) when is_binary(value), do: value

  defp to_text(value) when is_integer(value) or is_float(value) or is_boolean(value),
    do: to_string(value)

  defp to_text(nil), do: ""
  defp to_text(value), do: Jason.encode!(value)
end
