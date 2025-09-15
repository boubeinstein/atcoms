defmodule AtcomsWeb.LocalePlug do
  @moduledoc """
  Plug to handle locale selection from URL params, session, or user preferences.
  """
  import Plug.Conn

  @locales ~w(en fr)

  def init(opts), do: opts

  def call(conn, _opts) do
    locale = get_locale(conn)

    Gettext.put_locale(AtcomsWeb.Gettext, locale)

    conn
    |> put_session(:locale, locale)
    |> assign(:locale, locale)
  end

  defp get_locale(conn) do
    # Priority order: URL param > session > user preference > browser > default
    cond do
      locale = conn.params["locale"] ->
        validate_locale(locale)

      locale = get_session(conn, :locale) ->
        validate_locale(locale)

      user = conn.assigns[:current_user] ->
        validate_locale(user.locale)

      locale = get_accept_language(conn) ->
        validate_locale(locale)

      true ->
        "en"
    end
  end

  defp validate_locale(locale) when locale in @locales, do: locale
  defp validate_locale(_), do: "en"

  defp get_accept_language(conn) do
    case get_req_header(conn, "accept-language") do
      [value | _] ->
        value
        |> String.split(",")
        |> Enum.map(&parse_language_option/1)
        |> Enum.sort_by(&elem(&1, 1), &>=/2)
        |> Enum.map(&elem(&1, 0))
        |> Enum.find(fn lang -> lang in @locales end)

      _ ->
        nil
    end
  end

  defp parse_language_option(option) do
    [lang | rest] = String.split(option, ";")
    lang = String.trim(lang) |> String.split("-") |> List.first() |> String.downcase()

    quality = case rest do
      ["q=" <> q] -> String.to_float(q)
      _ -> 1.0
    end

    {lang, quality}
  rescue
    _ -> {String.trim(option), 1.0}
  end
end