defmodule PipelineStageDuration do
  @moduledoc """
  Days spent in each pipeline stage, from a stage-history CSV with the columns
  `deal,stage,entered,exited` (dates as YYYY-MM-DD; leave `exited` empty for a deal still in the stage).
  Open rows are measured up to the `as_of` date you pass.
  """

  @type stat :: %{stage: String.t(), deals: non_neg_integer(), avg: float(), median: float(), longest: non_neg_integer()}

  @doc "Parse the CSV text into stage rows `{stage, days}`."
  @spec parse(String.t(), Date.t()) :: {:ok, [{String.t(), non_neg_integer()}]} | {:error, String.t()}
  def parse(text, as_of) do
    [header | rows] = text |> String.split(~r/\r?\n/, trim: true)
    cols = header |> String.split(",") |> Enum.map(&String.trim/1)

    case Enum.all?(~w(deal stage entered exited), &(&1 in cols)) do
      false ->
        {:error, "columns needed: deal, stage, entered, exited"}

      true ->
        rows
        |> Enum.reduce_while({:ok, []}, fn row, {:ok, acc} ->
          m = Enum.zip(cols, row |> String.split(",") |> Enum.map(&String.trim/1)) |> Map.new()

          with {:ok, entered} <- Date.from_iso8601(Map.get(m, "entered", "")),
               {:ok, exited} <- exit_date(Map.get(m, "exited", ""), as_of),
               days when days >= 0 <- Date.diff(exited, entered) do
            {:cont, {:ok, [{m["stage"], days} | acc]}}
          else
            _ -> {:halt, {:error, "bad dates for deal #{inspect(Map.get(m, "deal"))}"}}
          end
        end)
        |> case do
          {:ok, list} -> {:ok, Enum.reverse(list)}
          err -> err
        end
    end
  end

  defp exit_date("", as_of), do: {:ok, as_of}
  defp exit_date(s, _), do: Date.from_iso8601(s)

  @doc "Average, median and longest days per stage, longest average first."
  @spec stats([{String.t(), non_neg_integer()}]) :: [stat]
  def stats(rows) do
    rows
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    |> Enum.map(fn {stage, days} ->
      %{stage: stage, deals: length(days), avg: Enum.sum(days) / length(days), median: median(days), longest: Enum.max(days)}
    end)
    |> Enum.sort_by(&{-&1.avg, &1.stage})
  end

  defp median(days) do
    s = Enum.sort(days)
    n = length(s)
    if rem(n, 2) == 1, do: Enum.at(s, div(n, 2)) * 1.0, else: (Enum.at(s, div(n, 2) - 1) + Enum.at(s, div(n, 2))) / 2
  end

  @doc "Printable table."
  @spec render([stat]) :: String.t()
  def render(stats) do
    head = String.pad_trailing("stage", 16) <> String.pad_leading("deals", 6) <> String.pad_leading("avg", 8) <> String.pad_leading("median", 8) <> String.pad_leading("longest", 9) <> "\n"

    head <>
      Enum.map_join(stats, "", fn s ->
        String.pad_trailing(s.stage, 16) <>
          String.pad_leading(Integer.to_string(s.deals), 6) <>
          String.pad_leading(f(s.avg), 8) <>
          String.pad_leading(f(s.median), 8) <>
          String.pad_leading(Integer.to_string(s.longest), 9) <> "\n"
      end)
  end

  defp f(v), do: :erlang.float_to_binary(v * 1.0, decimals: 1)
end
