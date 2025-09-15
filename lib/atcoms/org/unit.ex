defmodule Atcoms.Org.Unit do
  use Ecto.Schema
  import Ecto.Changeset

  schema "units" do
    field :code, :string
    field :name, :string
    field :name_fr, :string
    field :active, :boolean, default: true

    belongs_to :section, Atcoms.Org.Section
    has_many :positions, Atcoms.Org.Position
    has_many :people, Atcoms.People.Person

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(unit, attrs) do
    unit
    |> cast(attrs, [:section_id, :code, :name, :name_fr, :active])
    |> validate_required([:section_id, :code, :name, :active])
    |> validate_length(:code, min: 1, max: 10)
    |> validate_length(:name, min: 1, max: 100)
    |> validate_length(:name_fr, max: 100)
    |> unique_constraint(:code)
    |> foreign_key_constraint(:section_id)
  end
end