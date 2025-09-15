defmodule AtcomsWeb.Router do
  use AtcomsWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {AtcomsWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug AtcomsWeb.LocalePlug
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", AtcomsWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  # Admin routes (requires authentication)
  scope "/admin", AtcomsWeb.Admin do
    pipe_through :browser
    # TODO: Add authentication pipeline

    get "/", DashboardController, :index
    resources "/users", UserController
    resources "/personnel", PersonnelController
    resources "/rosters", RosterController
    resources "/frms", FrmsController
  end

  # Other scopes may use custom stacks.
  # scope "/api", AtcomsWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:atcoms, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: AtcomsWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
