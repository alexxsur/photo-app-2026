ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module TestMethodStubs
  def with_stubbed_class_method(klass, name, replacement)
    original = klass.method(name)
    klass.define_singleton_method(name, &replacement)
    yield
  ensure
    klass.define_singleton_method(name, &original.to_proc)
  end
end

module ActiveSupport
  class TestCase
    include TestMethodStubs

    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end
