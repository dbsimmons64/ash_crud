defmodule AshCrud.Dsl do
  @create %Spark.Dsl.Section{
    name: :create,
    describe: "Define attribute for a CRUD delete",
    schema: [
      layout: [
        type: {:fun, 1}
      ]
    ]
  }
  @read %Spark.Dsl.Section{
    name: :read,
    describe: "Define attribute for a CRUD delete",
    schema: [
      layout: [
        type: {:fun, 1}
      ]
    ]
  }
  @update %Spark.Dsl.Section{
    name: :update,
    describe: "Define attribute for a CRUD delete",
    schema: [
      layout: [
        type: {:fun, 1}
      ]
    ]
  }
  @delete %Spark.Dsl.Section{
    name: :delete,
    describe: "Define attribute for a CRUD delete",
    schema: [
      layout: [
        type: {:fun, 1}
      ]
    ]
  }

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
    ],
    sections: [@create, @read, @update, @delete]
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
