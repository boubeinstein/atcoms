defmodule Atcoms.Accounts.Role do
  use Ecto.Schema
  import Ecto.Changeset

  schema "roles" do
    field :name, :string
    field :description, :string
    field :description_fr, :string

    many_to_many :users, Atcoms.Accounts.User, join_through: "user_roles"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(role, attrs) do
    role
    |> cast(attrs, [:name, :description, :description_fr])
    |> validate_required([:name])
    |> unique_constraint(:name)
  end
end