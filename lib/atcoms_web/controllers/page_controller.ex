defmodule AtcomsWeb.PageController do
  use AtcomsWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
