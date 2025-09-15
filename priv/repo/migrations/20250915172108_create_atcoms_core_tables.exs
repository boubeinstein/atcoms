defmodule Atcoms.Repo.Migrations.CreateAtcomsCoreTables do
  use Ecto.Migration

  def change do
    # Create extensions
    execute "CREATE EXTENSION IF NOT EXISTS citext", ""
    execute "CREATE EXTENSION IF NOT EXISTS btree_gist", ""

    # Enum types
    execute """
    CREATE TYPE role_enum AS ENUM (
      'system_admin', 'ops_manager', 'supervisor', 'planner',
      'controller', 'instructor_ojti', 'assessor', 'viewer'
    )
    """, "DROP TYPE role_enum"

    execute """
    CREATE TYPE session_type AS ENUM (
      'OPS', 'OJTI', 'CHECK', 'SIM'
    )
    """, "DROP TYPE session_type"

    execute """
    CREATE TYPE violation_severity AS ENUM (
      'info', 'warning', 'error', 'critical'
    )
    """, "DROP TYPE violation_severity"

    execute """
    CREATE TYPE shift_type AS ENUM (
      'morning', 'day', 'evening', 'night'
    )
    """, "DROP TYPE shift_type"

    # ===== ACCOUNTS CONTEXT =====

    create table(:users) do
      add :email, :citext, null: false
      add :hashed_password, :string, null: false
      add :role, :role_enum, null: false, default: "viewer"
      add :locale, :string, size: 2, default: "en"
      add :theme, :string, default: "light"
      add :timezone, :string, default: "UTC"
      add :confirmed_at, :utc_datetime
      add :locked_at, :utc_datetime
      add :last_login_at, :utc_datetime

      timestamps(type: :utc_datetime)
    end

    create unique_index(:users, [:email])
    create index(:users, [:role])

    create table(:users_tokens) do
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :token, :binary, null: false
      add :context, :string, null: false
      add :sent_to, :string

      timestamps(type: :utc_datetime, updated_at: false)
    end

    create index(:users_tokens, [:user_id])
    create unique_index(:users_tokens, [:context, :token])

    # ===== ORG CONTEXT =====

    create table(:sections) do
      add :code, :string, null: false
      add :name, :string, null: false
      add :name_fr, :string, null: false
      add :active, :boolean, default: true
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create unique_index(:sections, [:code])
    create index(:sections, [:active])

    create table(:units) do
      add :section_id, references(:sections, on_delete: :restrict), null: false
      add :code, :string, null: false
      add :name, :string, null: false
      add :name_fr, :string, null: false
      add :active, :boolean, default: true
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create unique_index(:units, [:section_id, :code])
    create index(:units, [:section_id])
    create index(:units, [:active])

    create table(:positions) do
      add :unit_id, references(:units, on_delete: :restrict), null: false
      add :code, :string, null: false
      add :name, :string, null: false
      add :name_fr, :string, null: false
      add :priority, :integer, null: false, default: 0
      add :active, :boolean, default: true
      add :requires_endorsement, :boolean, default: true
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create unique_index(:positions, [:unit_id, :code])
    create index(:positions, [:unit_id])
    create index(:positions, [:active])

    # ===== PEOPLE CONTEXT =====

    create table(:personnel) do
      add :user_id, references(:users, on_delete: :restrict)
      add :employee_id, :string, null: false
      add :first_name, :string, null: false
      add :last_name, :string, null: false
      add :initials, :string, size: 3, null: false
      add :section_id, references(:sections, on_delete: :restrict)
      add :unit_id, references(:units, on_delete: :restrict)
      add :active, :boolean, default: true
      add :hire_date, :date
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create unique_index(:personnel, [:employee_id])
    create unique_index(:personnel, [:user_id])
    create index(:personnel, [:section_id])
    create index(:personnel, [:unit_id])
    create index(:personnel, [:active])
    create index(:personnel, [:initials])

    create table(:endorsements) do
      add :person_id, references(:personnel, on_delete: :delete_all), null: false
      add :position_id, references(:positions, on_delete: :restrict), null: false
      add :valid_from, :date, null: false
      add :valid_until, :date
      add :instructor_qualified, :boolean, default: false
      add :assessor_qualified, :boolean, default: false
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create unique_index(:endorsements, [:person_id, :position_id])
    create index(:endorsements, [:person_id])
    create index(:endorsements, [:position_id])
    create index(:endorsements, [:valid_from])
    create index(:endorsements, [:valid_until])

    create table(:licenses) do
      add :person_id, references(:personnel, on_delete: :delete_all), null: false
      add :license_type, :string, null: false
      add :license_number, :string, null: false
      add :issued_date, :date, null: false
      add :expiry_date, :date
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create index(:licenses, [:person_id])
    create index(:licenses, [:license_type])
    create index(:licenses, [:expiry_date])

    # ===== ROSTER CONTEXT =====

    create table(:shift_templates) do
      add :code, :string, null: false
      add :name, :string, null: false
      add :name_fr, :string, null: false
      add :shift_type, :shift_type, null: false
      add :start_time, :time, null: false
      add :end_time, :time, null: false
      add :duration_minutes, :integer, null: false
      add :effective_from, :date, null: false
      add :effective_until, :date
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create unique_index(:shift_templates, [:code, :effective_from])
    create index(:shift_templates, [:shift_type])
    create index(:shift_templates, [:effective_from])

    create table(:rosters) do
      add :name, :string, null: false
      add :start_date, :date, null: false
      add :end_date, :date, null: false
      add :published, :boolean, default: false
      add :published_at, :utc_datetime
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create index(:rosters, [:start_date])
    create index(:rosters, [:end_date])
    create index(:rosters, [:published])

    create table(:shifts) do
      add :roster_id, references(:rosters, on_delete: :delete_all), null: false
      add :person_id, references(:personnel, on_delete: :restrict), null: false
      add :position_id, references(:positions, on_delete: :restrict), null: false
      add :shift_template_id, references(:shift_templates, on_delete: :restrict)
      add :date, :date, null: false
      add :start_time, :utc_datetime, null: false
      add :end_time, :utc_datetime, null: false
      add :is_night_duty, :boolean, default: false
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create index(:shifts, [:roster_id])
    create index(:shifts, [:person_id])
    create index(:shifts, [:position_id])
    create index(:shifts, [:date])
    create index(:shifts, [:start_time])
    create index(:shifts, [:is_night_duty])

    # Note: Overlapping constraints will be added later when btree_gist is fully configured

    create table(:duty_periods) do
      add :person_id, references(:personnel, on_delete: :delete_all), null: false
      add :start_time, :utc_datetime, null: false
      add :end_time, :utc_datetime, null: false
      add :duration_minutes, :integer, null: false
      add :is_night_duty, :boolean, default: false
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create index(:duty_periods, [:person_id])
    create index(:duty_periods, [:start_time])
    create index(:duty_periods, [:is_night_duty])

    create table(:absences) do
      add :person_id, references(:personnel, on_delete: :delete_all), null: false
      add :start_date, :date, null: false
      add :end_date, :date, null: false
      add :absence_type, :string, null: false
      add :reason, :text
      add :approved, :boolean, default: false
      add :approved_by_id, references(:users, on_delete: :restrict)
      add :approved_at, :utc_datetime
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create index(:absences, [:person_id])
    create index(:absences, [:start_date])
    create index(:absences, [:end_date])
    create index(:absences, [:absence_type])
    create index(:absences, [:approved])

    # ===== SESSIONS CONTEXT =====

    create table(:sessions) do
      add :person_id, references(:personnel, on_delete: :delete_all), null: false
      add :position_id, references(:positions, on_delete: :restrict), null: false
      add :session_type, :session_type, null: false
      add :date, :date, null: false
      add :start_time, :utc_datetime, null: false
      add :end_time, :utc_datetime, null: false
      add :duration_minutes, :integer, null: false
      add :instructor_id, references(:personnel, on_delete: :restrict)
      add :assessor_id, references(:personnel, on_delete: :restrict)
      add :validated, :boolean, default: false
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create index(:sessions, [:person_id])
    create index(:sessions, [:position_id])
    create index(:sessions, [:session_type])
    create index(:sessions, [:date])
    create index(:sessions, [:instructor_id])
    create index(:sessions, [:assessor_id])

    # ===== FRMS CONTEXT =====

    create table(:frms_rulesets) do
      add :version, :string, null: false
      add :name, :string, null: false
      add :name_fr, :string, null: false
      add :description, :text
      add :description_fr, :text
      add :effective_from, :date, null: false
      add :effective_until, :date
      add :scope_type, :string # global, section, unit, position, role
      add :scope_id, :integer
      add :rules, :map, null: false
      add :active, :boolean, default: false
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create unique_index(:frms_rulesets, [:version])
    create index(:frms_rulesets, [:effective_from])
    create index(:frms_rulesets, [:active])
    create index(:frms_rulesets, [:scope_type, :scope_id])

    create table(:frms_violations) do
      add :person_id, references(:personnel, on_delete: :delete_all), null: false
      add :ruleset_id, references(:frms_rulesets, on_delete: :restrict), null: false
      add :rule_code, :string, null: false
      add :severity, :violation_severity, null: false
      add :detected_at, :utc_datetime, null: false
      add :period_start, :utc_datetime, null: false
      add :period_end, :utc_datetime, null: false
      add :message, :text, null: false
      add :message_fr, :text, null: false
      add :resolved, :boolean, default: false
      add :resolved_at, :utc_datetime
      add :resolved_by_id, references(:users, on_delete: :restrict)
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create index(:frms_violations, [:person_id])
    create index(:frms_violations, [:ruleset_id])
    create index(:frms_violations, [:rule_code])
    create index(:frms_violations, [:severity])
    create index(:frms_violations, [:detected_at])
    create index(:frms_violations, [:resolved])

    create table(:frms_metrics) do
      add :person_id, references(:personnel, on_delete: :delete_all), null: false
      add :date, :date, null: false
      add :metric_type, :string, null: false
      add :window_days, :integer, null: false
      add :value, :decimal, null: false
      add :threshold, :decimal
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create unique_index(:frms_metrics, [:person_id, :date, :metric_type, :window_days])
    create index(:frms_metrics, [:person_id])
    create index(:frms_metrics, [:date])
    create index(:frms_metrics, [:metric_type])

    # ===== SLA CONTEXT =====

    create table(:sla_definitions) do
      add :code, :string, null: false
      add :name, :string, null: false
      add :name_fr, :string, null: false
      add :description, :text
      add :description_fr, :text
      add :target_type, :string, null: false # coverage, response_time, availability
      add :target_value, :decimal, null: false
      add :measurement_unit, :string, null: false
      add :effective_from, :date, null: false
      add :effective_until, :date
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create unique_index(:sla_definitions, [:code, :effective_from])
    create index(:sla_definitions, [:target_type])
    create index(:sla_definitions, [:effective_from])

    create table(:sla_measurements) do
      add :sla_definition_id, references(:sla_definitions, on_delete: :restrict), null: false
      add :measured_at, :utc_datetime, null: false
      add :period_start, :utc_datetime, null: false
      add :period_end, :utc_datetime, null: false
      add :measured_value, :decimal, null: false
      add :target_met, :boolean, null: false
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create index(:sla_measurements, [:sla_definition_id])
    create index(:sla_measurements, [:measured_at])
    create index(:sla_measurements, [:target_met])

    # ===== AUDIT TABLES =====

    create table(:audit_logs) do
      add :user_id, references(:users, on_delete: :restrict)
      add :action, :string, null: false
      add :resource_type, :string, null: false
      add :resource_id, :integer
      add :changes, :map
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime, updated_at: false)
    end

    create index(:audit_logs, [:user_id])
    create index(:audit_logs, [:action])
    create index(:audit_logs, [:resource_type, :resource_id])
    create index(:audit_logs, [:inserted_at])

    # ===== AIRSPACE BOUNDARIES =====

    create table(:airspace_boundaries) do
      add :sector_code, :string, null: false
      add :name, :string, null: false
      add :name_fr, :string, null: false
      add :geometry, :map, null: false # GeoJSON format
      add :altitude_lower, :integer # in feet
      add :altitude_upper, :integer # in feet
      add :active, :boolean, default: true
      add :metadata, :map, default: %{}

      timestamps(type: :utc_datetime)
    end

    create unique_index(:airspace_boundaries, [:sector_code])
    create index(:airspace_boundaries, [:active])
  end
end