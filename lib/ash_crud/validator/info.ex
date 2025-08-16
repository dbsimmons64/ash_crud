defmodule AshCrud.Validator.Info do
  use Spark.InfoGenerator,
    extension: AshCrud.Dsl,
    sections: [:crud, [:crud, :wibble]]
end
