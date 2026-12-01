# frozen_string_literal: true

module Gamefic
  # The plot is the central narrative. It provides a script interface with
  # methods for creating entities, actions, scenes, and hooks.
  #
  class Plot < Narrative
    # @return [Array<Chapter>]
    attr_reader :chapters

    def initialize
      super
      # Initialize chapters one at a time for progressive access
      @chapters = []
      # An array and a hash are both necessary because the order of the hash
      # keys is not guaranteed in Opal
      self.class.chapter_list.each do |chap|
        @chapters.push chap.new(self, **unproxy(self.class.chapter_map[chap]))
      end
    end

    def entities
      super.concat chapters.flat_map(&:entities)
    end

    def proxy(*args)
      Proxy::Attr.new(*args).fetch(self)
    end

    # @param player [Gamefic::Actor]
    # @return [Gamefic::Actor]
    def introduce(player = Gamefic::Actor.new)
      super.tap do |player|
        chapters.each { |chapter| chapter.introduce player }
      end
    end

    # @param active [Gamefic::Active]
    # @return [Gamefic::Active]
    def cast(active)
      active.narratives.add self
      chapters.each { |chapter| chapter.cast active }
      player_set.add active
      entity_set.add active
      active
    end

    def uncast(actor)
      subplots.each { |sp| sp.uncast actor }
      chapters.each { |chapter| chapter.uncast active }
      super
    end

    # Get an array of all the current subplots.
    #
    # @return [Array<Subplot>]
    def subplots
      @subplots ||= []
    end

    # Start a new subplot based on the provided class.
    #
    # @param subplot_class [Class<Gamefic::Subplot>] The Subplot class
    # @param introduce [Gamefic::Actor, Array<Gamefic::Actor>] Players to introduce
    # @param config [Hash] Subplot configuration
    # @return [Gamefic::Subplot]
    def branch subplot_class = Gamefic::Subplot, introduce: [], **config
      subplot_class.new(self, introduce: introduce, **config)
                   .tap { |sub| subplots.push sub }
    end

    def inspect
      "#<#{self.class}>"
    end

    # Complete a game turn.
    #
    # In addition to running its own applicable conclude blocks, the Plot class
    # will also handle conclude blocks for its chapters and subplots.
    #
    # @return [void]
    def turn
      super
      subplots.each(&:conclude) if concluding?
      chapters.delete_if(&:concluding?)
      subplots.delete_if(&:concluding?)
    end

    def ready_blocks
      super + subplots.flat_map(&:ready_blocks)
    end

    def update_blocks
      super + subplots.flat_map(&:update_blocks)
    end

    def player_output_blocks
      super + subplots.flat_map(&:player_output_blocks)
    end

    def responses
      super + chapters.flat_map(&:responses)
    end

    def responses_for(*verbs)
      (chapters.reverse.flat_map { |chap| chap.responses_for(*verbs) }) + super
    end

    def syntaxes
      super + chapters.flat_map(&:syntaxes)
    end

    def find_and_bind(symbol)
      super + chapters.flat_map { |chap| chap.find_and_bind(symbol) }
    end

    # Append a chapter to the plot.
    #
    # @note Only one instance of a chapter class can be appended at a time, so
    #   previous chapter configurations will be overwritten.
    #
    # @param chapter [Class<Chapter>]
    def self.chapter(chapter, **config)
      Gamefic.logger.warn "Overwriting existing chapter #{chapter}" if chapter_map.key?(chapter)

      chapter_list.push chapter unless chapter_list.include?(chapter)
      chapter_map[chapter] = config
    end
    class << self
      alias append chapter
    end

    # A hash of chapters and their configurations.
    #
    # @return [Hash{Class<Chapter> => Hash{Symbol => Object}}]
    def self.chapter_map
      @chapter_map ||= {}
    end

    # A list of appended chapters.
    #
    # @return [Array<Class<Chapter>>]
    def self.chapter_list
      @chapter_list ||= []
    end

    # @!macro plot.bind_from_chapter
    #   @!method ${-1}
    #   @!method self.${-1}
    #     @return [Proxy]
    #
    # @param klass [Class<Chapter>] Chapter class
    # @param name [Symbol] Name of chapter method
    # @param as [Symbol, nil] Optional alias
    # @return [void]
    def self.bind_from_chapter(klass, name, as = nil)
      define_method(as || name) { Proxy::Attr.new(klass, name).fetch(self) }
      define_singleton_method(as || name) { Proxy::Attr.new(klass, name) }
    end
  end
end
