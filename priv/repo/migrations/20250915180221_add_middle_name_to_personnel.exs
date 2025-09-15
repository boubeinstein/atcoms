defmodule Atcoms.Repo.Migrations.AddMiddleNameToPersonnel do
  use Ecto.Migration

  def change do
    alter table(:personnel) do
      add :middle_name, :string
    end
  end
end