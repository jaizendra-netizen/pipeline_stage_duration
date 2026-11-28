defmodule Mix.Tasks.Pipeline.StageDuration do
  @shortdoc "Days deals spend in each stage, from a stage-history CSV"
  @moduledoc """
  Usage: `mix pipeline.stage_duration history.csv [--as-of 2026-11-28]`

  CSV columns: deal, stage, entered, exited. Background: https://www.onegtmlab.dev/glossary/middle-of-funnel
  """
  use Mix.Task

  @impl true
  def run(args) do
    {opts, files, _} = OptionParser.parse(args, strict: [as_of: :string])

    case files do
      [file] ->
        as_of = if opts[:as_of], do: Date.from_iso8601!(opts[:as_of]), else: Date.utc_today()

        with {:ok, text} <- File.read(file),
             {:ok, rows} <- PipelineStageDuration.parse(text, as_of) do
          rows |> PipelineStageDuration.stats() |> PipelineStageDuration.render() |> Mix.shell().info()
        else
          {:error, reason} -> Mix.raise("error: #{inspect(reason)}")
        end

      _ ->
        Mix.raise("usage: mix pipeline.stage_duration history.csv [--as-of 2026-11-28]")
    end
  end
end
