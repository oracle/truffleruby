require_relative '../../spec_helper'
require_relative 'shared/rand'

describe "Random.random_number" do
  it_behaves_like :random_number, :random_number, Random.new

  it_behaves_like :random_number, :random_number, Random

  it "raises an ArgumentError when the range boundaries do not respond to #-" do
    -> { Random.random_number("a".."z") }.should.raise(ArgumentError, "invalid argument - a..z")
  end
end
