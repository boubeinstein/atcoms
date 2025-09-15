defmodule Atcoms.AccountsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Atcoms.Accounts` context.
  """

  @doc """
  Generate a user.
  """
  def user_fixture(attrs \\ %{}) do
    {:ok, user} =
      attrs
      |> Enum.into(%{
        email: "some email",
        name: "some name"
      })
      |> Atcoms.Accounts.create_user()

    user
  end
end
