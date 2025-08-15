defmodule AshCrudWeb.Resource.ShowLive do
  use AshCrudWeb, :live_view

  def mount(%{"resource" => resource, "id" => record_id}, _session, socket) do
    resource = resource |> String.split(".") |> Enum.map(&String.capitalize/1) |> Module.concat()
    short_name = Ash.Resource.Info.short_name(resource) |> Atom.to_string() |> String.capitalize()
    record = Ash.get!(resource, record_id)

    attributes =
      Spark.Dsl.Extension.get_opt(resource, [:crud], :attributes, nil, true)

    root_url =
      Spark.Dsl.Extension.get_opt(resource, [:crud], :root_url, nil, true)

    layout = "Layouts.app"

    socket =
      socket
      |> assign(:page_title, "Show #{short_name}")
      |> assign(:resource, resource)
      |> assign(:attributes, attributes)
      |> assign(:root_url, root_url)
      |> assign(:layout, layout)
      |> assign(:record, record)

    {:ok, socket}
  end

  # def render(assigns) do
  #   VetWeb.Owners.Foo.anything(assigns)
  # end

  def render(assigns) do
    ~H"""
    <Layouts.app {assigns}>
      <.list :for={field <- @attributes}>
        <:item title={String.capitalize(Atom.to_string(field))}>
          {Map.get(@record, field)}
        </:item>
      </.list>
      <div class="py-4">
        <.link navigate={"#{@root_url}/#{@resource}"}>
          Back to Index
        </.link>
      </div>
    </Layouts.app>
    """
  end
end
