defmodule AtcomsWeb.Admin.FrmsController do
  use AtcomsWeb, :controller

  def index(conn, _params) do
    text(conn, "FRMS Admin OK")
  end

  def show(conn, %{"id" => id}) do
    text(conn, "FRMS #{id} OK")
  end

  def new(conn, _params) do
    text(conn, "New FRMS OK")
  end

  def create(conn, _params) do
    text(conn, "Create FRMS OK")
  end

  def edit(conn, %{"id" => id}) do
    text(conn, "Edit FRMS #{id} OK")
  end

  def update(conn, %{"id" => id}) do
    text(conn, "Update FRMS #{id} OK")
  end

  def delete(conn, %{"id" => id}) do
    text(conn, "Delete FRMS #{id} OK")
  end
end