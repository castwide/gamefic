# frozen_string_literal: true

module Gamefic
  module Proxy
    class Attr < Base
      def fetch(narrative)
        args.inject(narrative) { |object, key| dig(object, key) }
      end

      private

      def dig(object, key)
        case key
        when ->(klass) { klass.is_a?(Class) && klass <= Chapter }
          object.chapters.that_are(key).first
        when Symbol
          object.send(key)
        else
          raise ArgumentError, "not #{key.inspect}"
        end
      end
    end
  end
end
