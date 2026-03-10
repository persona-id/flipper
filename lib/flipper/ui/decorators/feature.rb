require 'delegate'
require 'flipper/ui/decorators/gate'
require 'flipper/ui/util'

module Flipper
  module UI
    module Decorators
      class Feature < SimpleDelegator
        include Comparable

        # Public: The feature being decorated.
        alias_method :feature, :__getobj__

        # Internal: Used to preload description if descriptions_source is
        # configured for Flipper::UI.
        attr_accessor :description

        # Internal: Used to preload actor names if actor_names_source is
        # configured for Flipper::UI.
        attr_accessor :actor_names

        # Public: Returns name titleized.
        def pretty_name
          @pretty_name ||= Util.titleize(name)
        end

        def color_class
          case feature.state
          when :on
            'bg-success'
          when :off
            'bg-danger'
          when :conditional
            'bg-warning'
          end
        end

        def gates_in_words
          # Check if feature is fully enabled but has explicitly disabled actors/groups
          if feature.boolean_value
            disabled_statuses = []
            
            if feature.explicitly_disabled_actors.count > 0
              disabled_statuses << %Q(<span data-toggle="tooltip" data-placement="bottom" title="#{Util.to_sentence(feature.explicitly_disabled_actors.to_a)}">) + Util.pluralize(feature.explicitly_disabled_actors.count, 'disabled actor', 'disabled actors') + "</span>"
            end

            if feature.explicitly_disabled_groups.count > 0
              disabled_statuses << %Q(<span data-toggle="tooltip" data-placement="bottom" title="#{Util.to_sentence(feature.explicitly_disabled_groups.map(&:name).to_a)}">) + Util.pluralize(feature.explicitly_disabled_groups.count, 'disabled group', 'disabled groups') + "</span>"
            end

            if disabled_statuses.empty?
              return "Fully Enabled"
            else
              return "Fully Enabled, except #{Util.to_sentence(disabled_statuses)}"
            end
          end

          statuses = []

          if feature.actors_value.count > 0
            statuses << %Q(<span data-toggle="tooltip" data-placement="bottom" title="#{Util.to_sentence(feature.actors_value.to_a)}">) + Util.pluralize(feature.actors_value.count, 'actor', 'actors') + "</span>"
          end

          if feature.groups_value.count > 0
            statuses << %Q(<span data-toggle="tooltip" data-placement="bottom" title="#{Util.to_sentence(feature.groups_value.to_a)}">) + Util.pluralize(feature.groups_value.count, 'group', 'groups') + "</span>"
          end

          if feature.percentage_of_actors_value > 0
            statuses << "#{feature.percentage_of_actors_value}% of actors"
          end

          if feature.percentage_of_time_value > 0
            statuses << "#{feature.percentage_of_time_value}% of time"
          end

          disabled_statuses = []
          
          if feature.explicitly_disabled_actors.count > 0
            disabled_statuses << %Q(<span data-toggle="tooltip" data-placement="bottom" title="#{Util.to_sentence(feature.explicitly_disabled_actors.to_a)}">) + Util.pluralize(feature.explicitly_disabled_actors.count, 'disabled actor', 'disabled actors') + "</span>"
          end

          if feature.explicitly_disabled_groups.count > 0
            disabled_statuses << %Q(<span data-toggle="tooltip" data-placement="bottom" title="#{Util.to_sentence(feature.explicitly_disabled_groups.map(&:name).to_a)}">) + Util.pluralize(feature.explicitly_disabled_groups.count, 'disabled group', 'disabled groups') + "</span>"
          end

          all_statuses = statuses + disabled_statuses
          Util.to_sentence(all_statuses)
        end

        def gate_state_title
          case feature.state
          when :on
            "Fully enabled"
          when :conditional
            "Conditionally enabled"
          else
            "Disabled"
          end
        end

        def pretty_enabled_gate_names
          enabled_gates.map { |gate| Util.titleize(gate.key) }.sort.join(', ')
        end

        StateSortMap = {
          on: 1,
          conditional: 2,
          off: 3,
        }.freeze

        def <=>(other)
          if state == other.state
            key <=> other.key
          else
            StateSortMap[state] <=> StateSortMap[other.state]
          end
        end
      end
    end
  end
end
