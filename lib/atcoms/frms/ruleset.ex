defmodule Atcoms.FRMS.Ruleset do
  use Ecto.Schema
  import Ecto.Changeset

  schema "frms_rulesets" do
    field :version, :string
    field :name, :string
    field :name_fr, :string
    field :description, :string
    field :description_fr, :string
    field :effective_from, :date
    field :effective_until, :date
    field :scope_type, :string
    field :scope_id, :integer
    field :rules, :map
    field :active, :boolean, default: false
    field :metadata, :map, default: %{}

    timestamps(type: :utc_datetime)
  end

  def changeset(ruleset, attrs) do
    ruleset
    |> cast(attrs, [:version, :name, :name_fr, :description, :description_fr,
                    :effective_from, :effective_until, :scope_type, :scope_id,
                    :rules, :active, :metadata])
    |> validate_required([:version, :name, :effective_from, :rules])
    |> unique_constraint(:version)
  end
end