defmodule AtcomsWeb.Admin.UserController do
  use AtcomsWeb, :controller

  def index(conn, _params) do
    text(conn, "Users Admin OK")
  end

  def show(conn, %{"id" => id}) do
    text(conn, "User #{id} OK")
  end

  def new(conn, _params) do
    text(conn, "New User OK")
  end

  def create(conn, _params) do
    text(conn, "Create User OK")
  end

  def edit(conn, %{"id" => id}) do
    text(conn, "Edit User #{id} OK")
  end

  def update(conn, %{"id" => id}) do
    text(conn, "Update User #{id} OK")
  end

  def delete(conn, %{"id" => id}) do
    text(conn, "Delete User #{id} OK")
  end
end