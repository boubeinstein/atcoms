defmodule Atcoms.Repo.Migrations.AddMultiRoleSupport do
  use Ecto.Migration

  def change do
    # Create roles table
    create table(:roles) do
      add :name, :string, null: false
      add :description, :string
      add :description_fr, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:roles, [:name])

    # Create many-to-many user_roles junction table
    create table(:user_roles, primary_key: false) do
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :role_id, references(:roles, on_delete: :delete_all), null: false
      add :granted_at, :utc_datetime, null: false
      add :granted_by_id, references(:users, on_delete: :restrict)

      timestamps(type: :utc_datetime, updated_at: false)
    end

    create unique_index(:user_roles, [:user_id, :role_id])
    create index(:user_roles, [:user_id])
    create index(:user_roles, [:role_id])

    # Drop the single role column from users table
    alter table(:users) do
      remove :role
    end
  end
end