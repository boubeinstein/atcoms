defmodule Atcoms.People.Person do
  use Ecto.Schema
  import Ecto.Changeset

  schema "personnel" do
    field :employee_id, :string
    field :first_name, :string
    field :middle_name, :string
    field :last_name, :string
    field :initials, :string
    field :active, :boolean, default: true
    field :hire_date, :date

    belongs_to :user, Atcoms.Accounts.User
    belongs_to :section, Atcoms.Org.Section
    belongs_to :unit, Atcoms.Org.Unit
    has_many :endorsements, Atcoms.People.Endorsement

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(person, attrs) do
    person
    |> cast(attrs, [:user_id, :employee_id, :first_name, :middle_name, :last_name, :initials, :section_id, :unit_id, :active, :hire_date])
    |> validate_required([:employee_id, :first_name, :last_name, :active])
    |> validate_length(:employee_id, min: 1, max: 20)
    |> validate_length(:first_name, min: 1, max: 50)
    |> validate_length(:last_name, min: 1, max: 50)
    |> validate_length(:initials, max: 10)
    |> unique_constraint(:employee_id)
    |> unique_constraint(:user_id)
    |> foreign_key_constraint(:user_id)
    |> foreign_key_constraint(:section_id)
    |> foreign_key_constraint(:unit_id)
  end
end