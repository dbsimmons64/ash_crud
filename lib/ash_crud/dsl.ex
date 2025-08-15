defmodule AshCrud.Dsl do
  @crud %Spark.Dsl.Section{
    name: :crud,
    schema: [
      attributes: [
        type: {:list, :atom},
        required: true,
        doc: "A list of atoms representing the attributes to use in the CRUD pages"
      ],
      root_url: [
        type: :string,
        required: true,
        doc: "The base of the url used for routing to CRUD pages"
      ]
    ]
  }

  # use Spark.Dsl.Extension, 
  #    sections: [@crud],
  #    verifiers: [
  #      Crud.Verifiers.VerifyAttributes 
  #    ]

  use Spark.Dsl.Extension,
    sections: [@crud],
    verifiers: [
      AshCrud.Verifiers.VerifyAttributes
    ]
end
