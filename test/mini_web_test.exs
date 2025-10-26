defmodule MiniWebTest do
  use ExUnit.Case
  doctest MiniWeb

  test "greets the world" do
    assert MiniWeb.hello() == :world
  end
end
