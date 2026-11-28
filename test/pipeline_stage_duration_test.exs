defmodule PipelineStageDurationTest do
  use ExUnit.Case

  @csv "deal,stage,entered,exited\na,s1,2026-11-01,2026-11-05\nb,s1,2026-11-01,2026-11-11\nc,s1,2026-11-01,\nd,s2,2026-11-01,2026-11-02\n"

  test "open rows are measured to the as-of date" do
    {:ok, rows} = PipelineStageDuration.parse(@csv, ~D[2026-11-21])
    assert {"s1", 20} in rows
  end

  test "average, median and longest" do
    {:ok, rows} = PipelineStageDuration.parse(@csv, ~D[2026-11-21])
    [s1, s2] = PipelineStageDuration.stats(rows)
    assert s1.stage == "s1" and s1.deals == 3 and s1.longest == 20 and s1.median == 10.0
    assert_in_delta s1.avg, 34 / 3, 1.0e-9
    assert s2.avg == 1.0
  end

  test "even count median" do
    assert [%{median: 3.0}] = PipelineStageDuration.stats([{"x", 2}, {"x", 4}])
  end

  test "exit before entry is an error" do
    assert {:error, _} = PipelineStageDuration.parse("deal,stage,entered,exited\na,s,2026-11-05,2026-11-01\n", ~D[2026-11-21])
  end

  test "missing columns" do
    assert {:error, "columns needed" <> _} = PipelineStageDuration.parse("a,b\n1,2\n", ~D[2026-11-21])
  end
end
