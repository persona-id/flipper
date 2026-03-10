module Flipper
  module Gates
    class DisabledGroup < Gate
      # Internal: The name of the gate. Used for instrumentation, etc.
      def name
        :disabled_group
      end

      # Internal: Name converted to value safe for adapter.
      def key
        :disabled_groups
      end

      def data_type
        :set
      end

      def enabled?(value)
        !value.empty?
      end

      # Internal: Checks if the gate is blocking an actor based on group membership.
      #
      # Returns true if gate blocks actor, false if not.
      def blocks?(context)
        return false unless context.actors?

        context.values.disabled_groups.any? do |name|
          context.actors.any? do |actor|
            Flipper.group(name).match?(actor, context)
          end
        end
      end

      def wrap(thing)
        Types::Group.wrap(thing)
      end

      def protects?(thing)
        thing.is_a?(Types::Group) || thing.is_a?(Symbol)
      end
    end
  end
end