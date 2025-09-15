defmodule AtcomsWeb.Admin.RosterController do
  use AtcomsWeb, :controller

  def index(conn, _params) do
    text(conn, "Roster Admin OK")
  end

  def show(conn, %{"id" => id}) do
    text(conn, "Roster #{id} OK")
  end

  def new(conn, _params) do
    text(conn, "New Roster OK")
  end

  def create(conn, _params) do
    text(conn, "Create Roster OK")
  end

  def edit(conn, %{"id" => id}) do
    text(conn, "Edit Roster #{id} OK")
  end

  def update(conn, %{"id" => id}) do
    text(conn, "Update Roster #{id} OK")
  end

  def delete(conn, %{"id" => id}) do
    text(conn, "Delete Roster #{id} OK")
  end
end