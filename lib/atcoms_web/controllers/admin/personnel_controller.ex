defmodule AtcomsWeb.Admin.PersonnelController do
  use AtcomsWeb, :controller

  def index(conn, _params) do
    text(conn, "Personnel Admin OK")
  end

  def show(conn, %{"id" => id}) do
    text(conn, "Personnel #{id} OK")
  end

  def new(conn, _params) do
    text(conn, "New Personnel OK")
  end

  def create(conn, _params) do
    text(conn, "Create Personnel OK")
  end

  def edit(conn, %{"id" => id}) do
    text(conn, "Edit Personnel #{id} OK")
  end

  def update(conn, %{"id" => id}) do
    text(conn, "Update Personnel #{id} OK")
  end

  def delete(conn, %{"id" => id}) do
    text(conn, "Delete Personnel #{id} OK")
  end
end