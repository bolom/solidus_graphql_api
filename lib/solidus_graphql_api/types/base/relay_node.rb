# frozen_string_literal: true

module SolidusGraphqlApi
  module Types
    module Base
      class RelayNode < Base::Object
        description "Base object with a stable database ID."

        field :id, ID,
              null: false,
              description: "Database ID."
      end
    end
  end
end
