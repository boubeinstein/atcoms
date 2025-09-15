defmodule Atcoms.Org.Position do
  use Ecto.Schema
  import Ecto.Changeset

  schema "positions" do
    field :code, :string
    field :name, :string
    field :name_fr, :string
    field :priority, :integer
    field :active, :boolean, default: true
    field :requires_endorsement, :boolean, default: false

    belongs_to :unit, Atcoms.Org.Unit
    has_many :endorsements, Atcoms.People.Endorsement

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(position, attrs) do
    position
    |> cast(attrs, [:unit_id, :code, :name, :name_fr, :priority, :active, :requires_endorsement])
    |> validate_required([:unit_id, :code, :name, :priority, :active])
    |> validate_length(:code, min: 1, max: 10)
    |> validate_length(:name, min: 1, max: 100)
    |> validate_length(:name_fr, max: 100)
    |> validate_number(:priority, greater_than: 0)
    |> unique_constraint(:code)
    |> foreign_key_constraint(:unit_id)
  end
end