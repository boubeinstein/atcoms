defmodule Atcoms.People.Endorsement do
  use Ecto.Schema
  import Ecto.Changeset

  schema "endorsements" do
    field :valid_from, :date
    field :valid_until, :date
    field :instructor_qualified, :boolean, default: false
    field :assessor_qualified, :boolean, default: false

    belongs_to :person, Atcoms.People.Person
    belongs_to :position, Atcoms.Org.Position

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(endorsement, attrs) do
    endorsement
    |> cast(attrs, [:person_id, :position_id, :valid_from, :valid_until, :instructor_qualified, :assessor_qualified])
    |> validate_required([:person_id, :position_id, :valid_from])
    |> validate_date_range()
    |> unique_constraint([:person_id, :position_id], name: :endorsements_person_id_position_id_index)
    |> foreign_key_constraint(:person_id)
    |> foreign_key_constraint(:position_id)
  end

  defp validate_date_range(changeset) do
    valid_from = get_field(changeset, :valid_from)
    valid_until = get_field(changeset, :valid_until)

    if valid_from && valid_until && Date.compare(valid_from, valid_until) == :gt do
      add_error(changeset, :valid_until, "must be after valid_from date")
    else
      changeset
    end
  end
end