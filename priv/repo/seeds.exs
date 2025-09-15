# Seeds for ATCOMS Platform
# This file contains essential seed data for development and testing

alias Atcoms.Repo
alias Atcoms.Accounts.{User, Role}
alias Atcoms.Org.{Section, Unit, Position}
alias Atcoms.People.{Person, Endorsement}
alias Atcoms.FRMS.{Ruleset}
import Ecto.Query

# Load FRMS rules from JSON
defmodule Atcoms.FRMS.Seed do
  def load!(json_path) do
    json_path
    |> File.read!()
    |> Jason.decode!()
    |> create_ruleset!()
  end

  defp create_ruleset!(json_data) do
    %Atcoms.FRMS.Ruleset{
      version: json_data["version"],
      name: "FRMS Rules v#{json_data["version"]}",
      name_fr: "Règles FRMS v#{json_data["version"]}",
      description: "Official FRMS rules based on ICAO Doc 9966",
      description_fr: "Règles FRMS officielles basées sur le Doc 9966 de l'OACI",
      effective_from: Date.from_iso8601!(json_data["effective_from"]),
      scope_type: "global",
      rules: json_data,
      active: true,
      metadata: %{
        "source_file" => "frms_rules.v1.json",
        "context" => json_data["context"]
      }
    }
    |> Repo.insert!(on_conflict: :nothing, conflict_target: :version)
  end
end

# Seed Roles
IO.puts("Seeding roles...")

roles = [
  %{name: "system_admin", description: "System Administrator", description_fr: "Administrateur système"},
  %{name: "ops_manager", description: "Operations Manager", description_fr: "Gestionnaire des opérations"},
  %{name: "supervisor", description: "Supervisor", description_fr: "Superviseur"},
  %{name: "planner", description: "Planner", description_fr: "Planificateur"},
  %{name: "controller", description: "Air Traffic Controller", description_fr: "Contrôleur aérien"},
  %{name: "instructor_ojti", description: "OJTI Instructor", description_fr: "Instructeur OJTI"},
  %{name: "assessor", description: "Assessor", description_fr: "Évaluateur"},
  %{name: "viewer", description: "Viewer", description_fr: "Observateur"}
]

created_roles = for role_attrs <- roles do
  %Role{}
  |> Role.changeset(role_attrs)
  |> Repo.insert!(on_conflict: :nothing, conflict_target: :name)
end

# Seed FRMS Rules
IO.puts("Loading FRMS rules...")
Atcoms.FRMS.Seed.load!("priv/config/frms_rules.v1.json")

# Seed Sections
IO.puts("Seeding sections...")

sections = [
  %{code: "ACC", name: "Area Control Centre", name_fr: "Centre de contrôle régional", active: true},
  %{code: "APP", name: "Approach Control", name_fr: "Contrôle d'approche", active: true},
  %{code: "TWR", name: "Tower Control", name_fr: "Tour de contrôle", active: true}
]

created_sections = for section_attrs <- sections do
  %Section{}
  |> Section.changeset(section_attrs)
  |> Repo.insert!(on_conflict: :nothing, conflict_target: :code)
end

# Seed Units
IO.puts("Seeding units...")

acc_section = Repo.get_by!(Section, code: "ACC")
app_section = Repo.get_by!(Section, code: "APP")
twr_section = Repo.get_by!(Section, code: "TWR")

units = [
  %{section_id: acc_section.id, code: "WEST", name: "West Sector", name_fr: "Secteur Ouest", active: true},
  %{section_id: acc_section.id, code: "EAST", name: "East Sector", name_fr: "Secteur Est", active: true},
  %{section_id: app_section.id, code: "APP1", name: "Approach Unit 1", name_fr: "Unité d'approche 1", active: true},
  %{section_id: twr_section.id, code: "TWR1", name: "Tower Unit 1", name_fr: "Unité tour 1", active: true}
]

created_units = for unit_attrs <- units do
  %Unit{}
  |> Unit.changeset(unit_attrs)
  |> Repo.insert!(on_conflict: :nothing, conflict_target: [:section_id, :code])
end

# Seed Positions
IO.puts("Seeding positions...")

west_unit = Repo.get_by!(Unit, code: "WEST")
east_unit = Repo.get_by!(Unit, code: "EAST")
app_unit = Repo.get_by!(Unit, code: "APP1")
twr_unit = Repo.get_by!(Unit, code: "TWR1")

positions = [
  %{unit_id: west_unit.id, code: "W1", name: "West 1", name_fr: "Ouest 1", priority: 1, requires_endorsement: true},
  %{unit_id: west_unit.id, code: "W2", name: "West 2", name_fr: "Ouest 2", priority: 2, requires_endorsement: true},
  %{unit_id: east_unit.id, code: "E1", name: "East 1", name_fr: "Est 1", priority: 1, requires_endorsement: true},
  %{unit_id: app_unit.id, code: "APP", name: "Approach", name_fr: "Approche", priority: 1, requires_endorsement: true},
  %{unit_id: twr_unit.id, code: "TWR", name: "Tower", name_fr: "Tour", priority: 1, requires_endorsement: true},
  %{unit_id: twr_unit.id, code: "GND", name: "Ground", name_fr: "Sol", priority: 2, requires_endorsement: true}
]

created_positions = for pos_attrs <- positions do
  %Position{}
  |> Position.changeset(pos_attrs)
  |> Repo.insert!(on_conflict: :nothing, conflict_target: [:unit_id, :code])
end

# Seed real personnel (19 names as required)
IO.puts("Seeding personnel...")

personnel_data = [
  %{first_name: "Abdoulaye", middle_name: "Bory", last_name: "Diallo",   initials: "ABD", employee_id: "RFIR-ATC-001"},
  %{first_name: "Osman",     middle_name: "Jr.",  last_name: "Kamara",   initials: "OJK", employee_id: "RFIR-ATC-002"},
  %{first_name: "Boubacar",  middle_name: "Siddy Ciré", last_name: "Diallo", initials: "BSD", employee_id: "RFIR-ATC-003"},
  %{first_name: "Joseph",    middle_name: "Oliver", last_name: "Simpson", initials: "JOS", employee_id: "RFIR-ATC-004"},
  %{first_name: "Johnson",   middle_name: "F.",   last_name: "Toe",      initials: "JFT", employee_id: "RFIR-ATC-005"},
  %{first_name: "Thierno",   middle_name: "Nassirou", last_name: "Diallo", initials: "TND", employee_id: "RFIR-ATC-006"},
  %{first_name: "Sheku",     middle_name: "Musa", last_name: "Kamara",   initials: "SMK", employee_id: "RFIR-ATC-007"},
  %{first_name: "Maurice",   middle_name: nil,    last_name: "Dopavogui", initials: "MD",  employee_id: "RFIR-ATC-008"},
  %{first_name: "Mohamed",   middle_name: nil,    last_name: "Kaba",      initials: "MK",  employee_id: "RFIR-ATC-009"},
  %{first_name: "Lancéi",    middle_name: nil,    last_name: "Keita",     initials: "LK",  employee_id: "RFIR-ATC-010"},
  %{first_name: "Jeremie",   middle_name: nil,    last_name: "Carson",    initials: "JC",  employee_id: "RFIR-ATC-011"},
  %{first_name: "Patrick",   middle_name: nil,    last_name: "Amara",     initials: "PA",  employee_id: "RFIR-ATC-012"},
  %{first_name: "Alimamy",   middle_name: nil,    last_name: "Sawaneh",   initials: "AS",  employee_id: "RFIR-ATC-013"},
  %{first_name: "Alimamy",   middle_name: "Saeed",last_name: "Kanu",      initials: "ASK", employee_id: "RFIR-ATC-014"},
  %{first_name: "Aboubacar", middle_name: "Malick", last_name: "Soumah",  initials: "AMS", employee_id: "RFIR-ATC-015"},
  %{first_name: "Frank",     middle_name: nil,    last_name: "Tuazama",   initials: "FT",  employee_id: "RFIR-ATC-016"},
  %{first_name: "John",      middle_name: "Jerrior", last_name: "Sieka",  initials: "JJS", employee_id: "RFIR-ATC-017"},
  %{first_name: "Mamoudou",  middle_name: "Junior", last_name: "Soumah",  initials: "MJS", employee_id: "RFIR-ATC-018"},
  %{first_name: "Lawrence",  middle_name: "K",    last_name: "Kolako",    initials: "LKK", employee_id: "RFIR-ATC-019"}
]

created_personnel = Enum.map(personnel_data, fn attrs ->
  %Person{}
  |> Person.changeset(attrs)
  |> Repo.insert!(
       on_conflict: {:replace, [:first_name, :middle_name, :last_name, :initials, :active]},
       conflict_target: :employee_id
     )
end)

IO.puts("\n✅ Seeding completed successfully!")
IO.puts("   - #{length(roles)} roles created")
IO.puts("   - #{length(sections)} sections created")
IO.puts("   - #{length(units)} units created")
IO.puts("   - #{length(positions)} positions created")
IO.puts("   - #{length(created_personnel)} personnel created")
IO.puts("   - FRMS rules loaded from JSON")
IO.puts("\n🔑 Ready for user creation and role assignment")