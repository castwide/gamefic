# frozen_string_literal: true

module Gamefic
  class Chapter < Narrative
    # @return [Plot]
    attr_reader :plot

    # @return [Hash]
    attr_reader :config

    # @param plot [Plot]
    def initialize(plot, **config)
      @plot = plot
      @concluding = false
      @config = config
      configure
      @config.freeze
      super()
    end

    def players
      plot.players
    end

    def conclude
      # @todo Void entities?
      @concluding = true
    end

    def concluding?
      @concluding
    end

    def branch(...)
      plot.branch(...)
    end

    # @!macro chapter.bind_from_plot
    #   @!method ${-1}
    #   @!method self.${-1}
    #     @return [Proxy]
    #
    # @param name [Symbol] Plot method name
    # @param as [Symbol, nil] Optional alias
    # @return [void]
    def self.bind_from_plot(name, as = nil)
      define_method(as || name) { plot.send(name) }
      define_singleton_method(as || name) { Proxy::Attr.new(name) }
    end

    def included_scripts
      super - plot.included_scripts
    end

    # Subclasses can override this method to handle additional configuration.
    #
    # @return [void]
    def configure; end

    class << self
      def config
        Proxy::Config.new
      end
    end
  end
end
