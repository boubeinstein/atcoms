defmodule Atcoms.Audit.Log do
  use Ecto.Schema
  import Ecto.Changeset

  schema "audit_logs" do
    field :action, :string
    field :resource_type, :string
    field :resource_id, :integer
    field :changes, :map
    field :metadata, :map, default: %{}

    belongs_to :user, Atcoms.Accounts.User

    timestamps(type: :utc_datetime, updated_at: false)
  end

  def changeset(log, attrs) do
    log
    |> cast(attrs, [:user_id, :action, :resource_type, :resource_id, :changes, :metadata])
    |> validate_required([:action, :resource_type])
    |> foreign_key_constraint(:user_id)
  end
end