#!/usr/bin/env elixir
# LOGBOOK index generator (Elixir).
#
# Scans LOGBOOK/features/feat-*.md (excluding INDEX.md and archive/),
# parses frontmatter (status, branch), extracts the H1 title, groups
# by status, sorts by last-touched (file mtime or latest YYYY-MM-DD
# heading inside ## Decisions, whichever is more recent), and writes
# LOGBOOK/features/INDEX.md.
#
# Run from the repo root:
#   mix run scripts/logbook_index.exs
#   elixir scripts/logbook_index.exs

defmodule LogbookIndex do
  @valid_statuses ~w(draft active shipped abandoned)
  @recent_shipped_days 90

  def run do
    features_dir = Path.join(["LOGBOOK", "features"])

    unless File.dir?(features_dir) do
      IO.puts(:stderr, "error: #{features_dir} not found. Run from the repo root.")
      System.halt(2)
    end

    rows =
      features_dir
      |> File.ls!()
      |> Enum.filter(&relevant_file?/1)
      |> Enum.map(&load_feature(features_dir, &1))

    today = Date.utc_today()
    cutoff = Date.add(today, -@recent_shipped_days)

    active = Enum.filter(rows, &(&1.status == "active"))
    draft = Enum.filter(rows, &(&1.status == "draft"))
    shipped_recent = Enum.filter(rows, &(&1.status == "shipped" and Date.compare(&1.last_touched, cutoff) != :lt))
    shipped_older = Enum.filter(rows, &(&1.status == "shipped" and Date.compare(&1.last_touched, cutoff) == :lt))
    abandoned = Enum.filter(rows, &(&1.status == "abandoned"))

    output =
      [
        "# Feature index",
        "",
        "_Generated: #{Date.to_iso8601(today)} by `scripts/logbook_index.exs`_",
        "",
        "## Active",
        "",
        render_table(active),
        "## Draft",
        "",
        render_table(draft),
        "## Recently shipped (last #{@recent_shipped_days} days)",
        "",
        render_table(shipped_recent),
        "## Older shipped",
        "",
        older_section(shipped_older),
        "## Abandoned",
        "",
        render_table(abandoned)
      ]
      |> Enum.join("\n")

    out_path = Path.join(features_dir, "INDEX.md")
    File.write!(out_path, output)
    IO.puts("wrote #{out_path} (#{length(rows)} features)")
  end

  defp relevant_file?(name) do
    String.starts_with?(name, "feat-") and String.ends_with?(name, ".md") and name != "INDEX.md"
  end

  defp load_feature(dir, name) do
    path = Path.join(dir, name)
    text = File.read!(path)
    {fm, body} = parse_frontmatter(text)
    status = Map.get(fm, "status", "draft") |> String.downcase()

    status =
      if status in @valid_statuses do
        status
      else
        IO.puts(:stderr, "warning: #{name} has unknown status '#{status}', treating as draft")
        "draft"
      end

    branch = Map.get(fm, "branch", Path.basename(name, ".md"))
    title = extract_title(body, Path.basename(name, ".md"))

    mtime_date =
      path
      |> File.stat!()
      |> Map.get(:mtime)
      |> elem(0)
      |> then(fn {y, m, d} -> Date.new!(y, m, d) end)

    last_decision = latest_decision_date(body)

    last_touched =
      case last_decision do
        nil -> mtime_date
        d -> if Date.compare(d, mtime_date) == :gt, do: d, else: mtime_date
      end

    %{filename: name, title: title, branch: branch, status: status, last_touched: last_touched}
  end

  defp parse_frontmatter(text) do
    if String.starts_with?(text, "---\n") do
      [_lead, rest] = String.split(text, "---\n", parts: 2)

      case String.split(rest, "\n---", parts: 2) do
        [block, body] ->
          fm =
            block
            |> String.split("\n", trim: true)
            |> Enum.reduce(%{}, fn line, acc ->
              case String.split(line, ":", parts: 2) do
                [k, v] -> Map.put(acc, String.trim(k), String.trim(v))
                _ -> acc
              end
            end)

          {fm, String.trim_leading(body, "\n")}

        _ ->
          {%{}, text}
      end
    else
      {%{}, text}
    end
  end

  defp extract_title(body, fallback) do
    body
    |> String.split("\n")
    |> Enum.find_value(fn line ->
      case line do
        "# " <> rest -> String.trim(rest)
        _ -> nil
      end
    end) || fallback
  end

  defp latest_decision_date(body) do
    case String.split(body, ~r/^## Decisions\s*$/m, parts: 2) do
      [_pre, tail] ->
        decisions_section =
          case String.split(tail, ~r/^## /m, parts: 2) do
            [section | _] -> section
          end

        Regex.scan(~r/^### (\d{4})-(\d{2})-(\d{2})\s*$/m, decisions_section)
        |> Enum.map(fn [_, y, m, d] -> Date.new!(String.to_integer(y), String.to_integer(m), String.to_integer(d)) end)
        |> case do
          [] -> nil
          dates -> Enum.max_by(dates, &Date.to_erl/1)
        end

      _ ->
        nil
    end
  end

  defp render_table([]), do: "_None._\n"

  defp render_table(rows) do
    sorted = Enum.sort_by(rows, & &1.last_touched, {:desc, Date})

    header = ["| Feature | Branch | Last touched |", "|---|---|---|"]

    body =
      Enum.map(sorted, fn r ->
        "| [#{r.title}](#{r.filename}) | `#{r.branch}` | #{Date.to_iso8601(r.last_touched)} |"
      end)

    Enum.join(header ++ body, "\n") <> "\n"
  end

  defp older_section([]) do
    "See [`archive/`](archive/) for features shipped more than #{@recent_shipped_days} days ago.\n"
  end

  defp older_section(rows) do
    render_table(rows) <>
      "\nOlder shipped features may be archived manually with `archive-feature.md` once mtime exceeds #{@recent_shipped_days} days.\n"
  end
end

LogbookIndex.run()
