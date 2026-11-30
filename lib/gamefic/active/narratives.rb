# frozen_string_literal: true

module Gamefic
  module Active
    # A narrative container for active entities.
    #
    class Narratives
      include Enumerable

      # @param narrative [Narrative]
      # @return [self]
      def add(narrative)
        narrative_array.push(narrative) unless narrative_array.include?(narrative)
        self
      end

      # @param narrative [Narrative]
      # @return [self]
      def delete(narrative)
        narrative_array.delete(narrative)
        self
      end

      def empty?
        narrative_array.empty?
      end

      # @return [Integer]
      def length
        narrative_array.length
      end

      def one?
        narrative_array.one?
      end

      # @return [Array<Response>]
      def responses
        narrative_array.flat_map(&:responses)
      end

      # @return [Array<Response>]
      def responses_for(*verbs)
        narrative_array.reverse.flat_map { |narr| narr.responses_for(*verbs) }
                       .reverse
                       .uniq(&:block)
                       .reverse
      end

      # @return [Array<Syntax>]
      def syntaxes
        narrative_array.flat_map(&:syntaxes)
      end

      # True if the specified verb is understood by any of the narratives.
      #
      # @param verb [String, Symbol]
      def understand?(verb)
        verb ? narrative_array.flat_map(&:synonyms).include?(verb.to_sym) : false
      end

      # @return [Array<Binding>]
      def before_commands
        narrative_array.flat_map(&:before_commands)
      end

      # @return [Array<Binding>]
      def after_commands
        narrative_array.flat_map(&:after_commands)
      end

      # @sg-ignore Type checker has trouble reconciling return type of `Set#each`
      #   with unresolved `generic<R>` of `Enumerable#each`
      def each(&block)
        narrative_array.each(&block)
      end

      # @return [Array<Narrative>]
      def that_are(*args)
        narrative_array.to_a.that_are(*args)
      end

      # @return [Array<Narrative>]
      def that_are_not(*args)
        narrative_array.to_a.that_are_not(*args)
      end

      # @return [Array<Entity>]
      def entities
        narrative_array.flat_map(&:entities)
      end

      # @return [Array<Binding>]
      def player_output_blocks
        narrative_array.flat_map(&:player_output_blocks).uniq(&:code)
      end

      private

      # @return [Array<Narrative>]
      def narrative_array
        @narrative_array ||= []
      end
    end
  end
end
