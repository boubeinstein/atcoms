defmodule Atcoms.Repo do
  use Ecto.Repo,
    otp_app: :atcoms,
    adapter: Ecto.Adapters.Postgres
end
