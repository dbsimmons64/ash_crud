defmodule AshCrudWeb.Resource.FormLive do
  use AshCrudWeb, :live_view

  def mount(%{"resource" => resource, "id" => record_id}, _session, socket) do
    resource = resource |> String.split(".") |> Enum.map(&String.capitalize/1) |> Module.concat()
    short_name = Ash.Resource.Info.short_name(resource) |> Atom.to_string() |> String.capitalize()
    record = Ash.get!(resource, record_id)

    attributes =
      Spark.Dsl.Extension.get_opt(resource, [:crud], :attributes, nil, true)

    form = AshPhoenix.Form.for_update(record, :update)

    root_url =
      Spark.Dsl.Extension.get_opt(resource, [:crud], :root_url, nil, true)

    socket =
      socket
      |> assign(:page_title, "Edit #{short_name}")
      |> assign(:resource, resource)
      |> assign(:attributes, attributes)
      |> assign(:root_url, root_url)
      |> assign(:form, to_form(form))

    socket =
      socket

    {:ok, socket}
  end

  def mount(%{"resource" => resource}, _session, socket) do
    resource = resource |> String.split(".") |> Enum.map(&String.capitalize/1) |> Module.concat()
    short_name = Ash.Resource.Info.short_name(resource) |> Atom.to_string() |> String.capitalize()
    form = AshPhoenix.Form.for_create(resource, :create)

    attributes =
      Spark.Dsl.Extension.get_opt(resource, [:crud], :attributes, nil, true)

    root_url =
      Spark.Dsl.Extension.get_opt(resource, [:crud], :root_url, nil, true)

    socket =
      socket
      |> assign(:page_title, "New #{short_name}")
      |> assign(:resource, resource)
      |> assign(:attributes, attributes)
      |> assign(:root_url, root_url)
      |> assign(:form, to_form(form))

    socket =
      socket

    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    <Layouts.app {assigns}>
      <.header>
        {@page_title}
      </.header>

      <.form for={@form} id="owner-form" phx-change="validate" phx-submit="save">

      <div :for={field <- @attributes}>
        <.input field={@form[field]} type="text" label={String.capitalize(Atom.to_string(field))} />
      </div>
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Owner</.button>
          <.button navigate={"#{@root_url}/#{@resource}"}>Cancel</.button>
        </footer>
      </.form>
    </Layouts.app>
    """
  end

  def handle_event("validate", %{"form" => form_data}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.validate(form, form_data)
      end)

    {:noreply, socket}
  end

  def handle_event("save", %{"form" => form_data}, socket) do
    case AshPhoenix.Form.submit(socket.assigns.form, params: form_data) do
      {:ok, _owner} ->
        socket =
          socket
          |> put_flash(:info, "Owner saved successfully")
          |> push_navigate(to: "/crud/#{socket.assigns.resource}")

        {:noreply, socket}

      {:error, form} ->
        socket =
          socket
          |> put_flash(:error, "Could not save owner data")
          |> assign(:form, form)

        dbg(socket.assigns.form)
        {:noreply, socket}
    end
  end
end
