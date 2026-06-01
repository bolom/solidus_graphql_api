# frozen_string_literal: true

# graphql-ruby 1.12 relies on backtrace matching inside Interface#included to
# detect `implements(...)`. Ruby 3.4 changes that stack shape and valid schema
# definitions raise during boot.
module SolidusGraphqlApi
  module GraphqlCompatibility
    module InterfaceDefinitionMethodsPatch
      def included(child_class)
        if !child_class.is_a?(Class)
          child_class.extend(GraphQL::Schema::Interface::DefinitionMethods)
          child_class.type_membership_class(type_membership_class)
          child_class.own_interfaces << self
          child_class.interfaces.reverse_each do |interface_defn|
            child_class.extend(interface_defn::DefinitionMethods)
          end

          unless child_class.instance_variable_defined?(:@_definition_methods)
            defn_methods_module = Module.new
            child_class.instance_variable_set(:@_definition_methods, defn_methods_module)
            child_class.const_set(:DefinitionMethods, defn_methods_module)
            child_class.extend(child_class::DefinitionMethods)
          end

          child_class.introspection(introspection)
          child_class.description(description)
          child_class.graphql_name(overridden_graphql_name) if overridden_graphql_name
          add_unresolved_type_error(child_class) unless child_class.const_defined?(:UnresolvedTypeError, false)
          super
        elsif child_class < GraphQL::Schema::Object
          nil
        else
          super
        end
      end
    end
  end
end

GraphQL::Schema::Interface::DefinitionMethods.prepend(
  SolidusGraphqlApi::GraphqlCompatibility::InterfaceDefinitionMethodsPatch
)
