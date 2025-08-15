defmodule AshCrud.Verifiers.VerifyAttributes do
  use Spark.Dsl.Verifier

  def verify(dsl_state) do
    # Get a list of the attributes defined for the crud section.
    # Loop through and ensure that the resource has the attribute defined.
    attributes = Spark.Dsl.Extension.get_opt(dsl_state, [:crud], :attributes, nil, true)

    result =
      Enum.reduce_while(attributes, :ok, fn attribute, _acc ->
        if Ash.Resource.Info.attribute(dsl_state, attribute) do
          # continue checking
          {:cont, :ok}
        else
          # stop and return error
          {:halt, {:error, attribute}}
        end
      end)

    case result do
      :ok ->
        :ok

      {:error, attribute} ->
        {:error,
         Spark.Error.DslError.exception(
           message: "Crud attribute: #{attribute} not a resource attribute",
           path: [:crud, :attributes],
           module: Spark.Dsl.Verifier.get_persisted(dsl_state, :module)
         )}
    end
  end
end
