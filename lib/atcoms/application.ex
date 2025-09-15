defmodule Atcoms.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      AtcomsWeb.Telemetry,
      Atcoms.Repo,
      {DNSCluster, query: Application.get_env(:atcoms, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Atcoms.PubSub},
      # Start Oban for background job processing
      {Oban, Application.fetch_env!(:atcoms, Oban)},
      # Start to serve requests, typically the last entry
      AtcomsWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Atcoms.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    AtcomsWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
