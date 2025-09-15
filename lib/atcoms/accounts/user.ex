defmodule Atcoms.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  @roles ~w(system_admin ops_manager supervisor planner controller instructor_ojti assessor viewer)a
  @themes ~w(light dark)
  @locales ~w(en fr)

  schema "users" do
    field :email, :string
    field :hashed_password, :string, redact: true
    field :password, :string, virtual: true, redact: true
    field :password_confirmation, :string, virtual: true, redact: true
    # Roles are now handled through many-to-many relationship
    field :locale, :string, default: "en"
    field :theme, :string, default: "light"
    field :timezone, :string, default: "UTC"
    field :confirmed_at, :utc_datetime
    field :locked_at, :utc_datetime
    field :last_login_at, :utc_datetime

    has_one :person, Atcoms.People.Person
    many_to_many :roles, Atcoms.Accounts.Role, join_through: "user_roles"
    has_many :audit_logs, Atcoms.Audit.Log

    timestamps(type: :utc_datetime)
  end

  def roles, do: @roles
  def themes, do: @themes
  def locales, do: @locales

  def registration_changeset(user, attrs, opts \\ []) do
    user
    |> cast(attrs, [:email, :password, :locale, :theme, :timezone])
    |> validate_email(opts)
    |> validate_password(opts)
    |> validate_inclusion(:theme, @themes)
    |> validate_inclusion(:locale, @locales)
    |> validate_timezone()
  end

  def email_changeset(user, attrs, opts \\ []) do
    user
    |> cast(attrs, [:email])
    |> validate_email(opts)
    |> case do
      %{changes: %{email: _}} = changeset -> changeset
      %{} = changeset -> add_error(changeset, :email, "did not change")
    end
  end

  def password_changeset(user, attrs, opts \\ []) do
    user
    |> cast(attrs, [:password])
    |> validate_confirmation(:password, message: "does not match password")
    |> validate_password(opts)
  end

  def settings_changeset(user, attrs) do
    user
    |> cast(attrs, [:locale, :theme, :timezone])
    |> validate_inclusion(:theme, @themes)
    |> validate_inclusion(:locale, @locales)
    |> validate_timezone()
  end

  def admin_changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :locale, :theme, :timezone, :locked_at])
    |> validate_email([])
    |> validate_inclusion(:theme, @themes)
    |> validate_inclusion(:locale, @locales)
    |> validate_timezone()
  end

  def confirm_changeset(user) do
    change(user, confirmed_at: DateTime.utc_now() |> DateTime.truncate(:second))
  end

  def login_changeset(user) do
    change(user, last_login_at: DateTime.utc_now() |> DateTime.truncate(:second))
  end

  def lock_changeset(user) do
    change(user, locked_at: DateTime.utc_now() |> DateTime.truncate(:second))
  end

  def unlock_changeset(user) do
    change(user, locked_at: nil)
  end

  def valid_password?(%__MODULE__{hashed_password: hashed_password}, password)
      when is_binary(hashed_password) and byte_size(password) > 0 do
    Bcrypt.verify_pass(password, hashed_password)
  end

  def valid_password?(_, _) do
    Bcrypt.no_user_verify()
    false
  end

  defp validate_email(changeset, opts) do
    changeset
    |> validate_required([:email])
    |> validate_format(:email, ~r/^[^\s]+@[^\s]+$/, message: "must have the @ sign and no spaces")
    |> validate_length(:email, max: 160)
    |> maybe_validate_unique_email(opts)
  end

  defp validate_password(changeset, opts) do
    changeset
    |> validate_required([:password])
    |> validate_length(:password, min: 12, max: 72)
    |> validate_format(:password, ~r/[a-z]/, message: "at least one lower case character")
    |> validate_format(:password, ~r/[A-Z]/, message: "at least one upper case character")
    |> validate_format(:password, ~r/[!?@#$%^&*_0-9]/, message: "at least one digit or punctuation character")
    |> maybe_hash_password(opts)
  end

  defp validate_timezone(changeset) do
    changeset
    |> validate_required([:timezone])
    |> validate_change(:timezone, fn :timezone, value ->
      if Timex.is_valid_timezone?(value) do
        []
      else
        [timezone: "is not a valid timezone"]
      end
    end)
  end

  defp maybe_hash_password(changeset, opts) do
    hash_password? = Keyword.get(opts, :hash_password, true)
    password = get_change(changeset, :password)

    if hash_password? && password && changeset.valid? do
      changeset
      |> validate_length(:password, max: 72, count: :bytes)
      |> put_change(:hashed_password, Bcrypt.hash_pwd_salt(password))
      |> delete_change(:password)
    else
      changeset
    end
  end

  defp maybe_validate_unique_email(changeset, opts) do
    if Keyword.get(opts, :validate_email, true) do
      changeset
      |> unsafe_validate_unique(:email, Atcoms.Repo)
      |> unique_constraint(:email)
    else
      changeset
    end
  end
end