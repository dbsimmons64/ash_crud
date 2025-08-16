defmodule AshCrudWeb.Resource.IndexLive do
  use AshCrudWeb, :live_view

  def mount(%{"resource" => resource} = _params, _session, socket) do
    resource = resource |> String.split(".") |> Enum.map(&String.capitalize/1) |> Module.concat()

    short_name = Ash.Resource.Info.short_name(resource) |> Atom.to_string() |> String.capitalize()
    plural_name = Ash.Resource.Info.plural_name(resource) |> atom_to_plural(short_name)

    attributes =
      Spark.Dsl.Extension.get_opt(resource, [:crud], :attributes, nil, true)

    root_url =
      Spark.Dsl.Extension.get_opt(resource, [:crud], :root_url, nil, true)

    crud_layout =
      Spark.Dsl.Extension.get_opt(resource, [:crud, :read], :layout, nil, true)

    records =
      resource
      |> Ash.Query.select(attributes)
      |> Ash.read!()

    socket =
      socket
      |> assign(:page_title, String.capitalize(short_name))
      |> assign(:resource, resource)
      |> assign(:attributes, attributes)
      |> assign(:short_name, short_name)
      |> assign(:plural_name, plural_name)
      |> assign(:root_url, root_url)
      |> assign(:crud_layout, crud_layout)
      |> assign(:records, records)

    {:ok, socket}
  end

  def render(assigns) do
    if assigns.crud_layout do
      assigns.crud_layout.(assigns)
    else
      ~H"""
      <Layouts.app {assigns}>
        <.header>
          Listing {@plural_name} 
          <:actions>
            <.button variant="primary" navigate={"#{@root_url}/#{@resource}/new"}>
              <.icon name="hero-plus" /> New {@short_name} 
            </.button>
          </:actions>
        </.header>
        <.table
          id="customers"
          rows={@records}
          row_click={fn record -> JS.navigate("#{@root_url}/#{@resource}/#{record.id}") end}
        >

          <:col 
            :let={record} 
            :for={field <- @attributes} 
            label={String.capitalize(Atom.to_string(field))}>
            {Map.get(record, field)}
          </:col>

          <:action :let={record}>
            <div class="sr-only">
              <.link navigate={"/crud/#{@resource}/#{record.id}"}>Show</.link>
            </div>
            <.link navigate={"/crud/#{@resource}/#{record.id}/edit"}>Edit</.link>
          </:action>
          <:action :let={record}>
            <.link
              phx-click={JS.push("delete-record", value: %{id: record.id}) |> hide("##{record.id}")}
              data-confirm="Are you sure?"
            >
              Delete
            </.link>
          </:action>
        </.table>

      </Layouts.app>
      """
    end
  end

  def handle_event("delete-record", %{"id" => record_id}, socket) do
    resource = socket.assigns.resource
    short_name = socket.assigns.short_name

    record = Ash.get!(resource, record_id)

    :ok = Ash.destroy(record)

    socket =
      socket
      |> put_flash(:info, "#{short_name} deleted successfully")
      |> push_navigate(to: "/crud/#{resource}")

    {:noreply, socket}
  end

  defp atom_to_plural(nil, short_name) do
    short_name <> "s"
  end

  defp atom_to_plural(plural_name, _short_name) do
    Atom.to_string(plural_name) |> String.capitalize()
  end
end
