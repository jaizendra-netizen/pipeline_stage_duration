defmodule PipelineStageDuration.MixProject do
  use Mix.Project

  def project do
    [
      app: :pipeline_stage_duration,
      version: "1.0.0",
      elixir: "~> 1.14",
      start_permanent: false,
      deps: [{:ex_doc, "~> 0.34", only: :dev, runtime: false}],
      docs: [main: "readme", extras: ["README.md"], source_url: "https://github.com/jaizendra-netizen/pipeline_stage_duration", homepage_url: "https://www.onegtmlab.dev/glossary/middle-of-funnel"],
      description: "Elixir library and Mix task that works out how many days deals spend in each pipeline stage (average, median, longest) from a stage-history CSV.",
      package: [
        licenses: ["MIT"],
        files: ~w(lib test mix.exs README.md LICENSE),
        links: %{
          "GitHub" => "https://github.com/jaizendra-netizen/pipeline_stage_duration",
          "Website" => "https://www.onegtmlab.dev/glossary/middle-of-funnel"
        }
      ]
    ]
  end

  def application, do: [extra_applications: [:logger]]
end
