defmodule Atcoms.Org.Section do
  use Ecto.Schema
  import Ecto.Changeset

  schema "sections" do
    field :code, :string
    field :name, :string
    field :name_fr, :string
    field :active, :boolean, default: true

    has_many :units, Atcoms.Org.Unit
    has_many :people, Atcoms.People.Person

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(section, attrs) do
    section
    |> cast(attrs, [:code, :name, :name_fr, :active])
    |> validate_required([:code, :name, :active])
    |> validate_length(:code, min: 1, max: 10)
    |> validate_length(:name, min: 1, max: 100)
    |> validate_length(:name_fr, max: 100)
    |> unique_constraint(:code)
  end
end