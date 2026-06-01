class Account < ApplicationRecord
  include Comparable
  extend Searchable
  attr_accessor :balance
  delegate :name, to: :owner

  define_method(:dynamic) { 1 }

  def method_missing(name, *args)
    super
  end
end
