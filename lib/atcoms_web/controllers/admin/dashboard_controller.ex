defmodule AtcomsWeb.Admin.DashboardController do
  use AtcomsWeb, :controller

  def index(conn, _params) do
    text(conn, "Admin Dashboard OK")
  end
end