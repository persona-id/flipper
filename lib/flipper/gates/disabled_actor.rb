module Flipper
  module Gates
    class DisabledActor < Gate
      # Internal: The name of the gate. Used for instrumentation, etc.
      def name
        :disabled_actor
      end

      # Internal: Name converted to value safe for adapter.
      def key
        :disabled_actors
      end

      def data_type
        :set
      end

      def enabled?(value)
        !value.empty?
      end

      # Internal: Checks if the gate is blocking an actor.
      #
      # Returns true if gate blocks actor, false if not.
      def blocks?(context)
        return false unless context.actors?

        context.actors.any? do |actor|
          context.values.disabled_actors.include?(actor.value)
        end
      end

      def wrap(actor)
        Types::Actor.wrap(actor)
      end

      def protects?(actor)
        Types::Actor.wrappable?(actor)
      end
    end
  end
end