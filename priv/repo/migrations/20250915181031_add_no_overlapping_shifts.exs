defmodule Atcoms.Repo.Migrations.AddNoOverlappingShifts do
  use Ecto.Migration

  def up do
    execute "CREATE EXTENSION IF NOT EXISTS btree_gist", ""
    execute ~S/
      ALTER TABLE shifts
      ADD CONSTRAINT no_overlapping_shifts
      EXCLUDE USING gist (
        person_id WITH =,
        tstzrange(start_time, end_time, '[]') WITH &&
      )
    /
  end

  def down do
    execute "ALTER TABLE shifts DROP CONSTRAINT IF EXISTS no_overlapping_shifts"
  end
end