require_relative '../../spec_helper'
require_relative 'shared/rand'

describe "Random.random_number" do
  it_behaves_like :random_number, :random_number, Random.new

  it_behaves_like :random_number, :random_number, Random

  it "raises an ArgumentError when the range boundaries do not respond to #-" do
    -> { Random.random_number("a".."z") }.should.raise(ArgumentError, "invalid argument - a..z")
  end

  it "raises Errno::EDOM when given an infinite or NaN Float" do
    -> { Random.random_number(Float::INFINITY) }.should.raise(Errno::EDOM)
    -> { Random.random_number(-Float::INFINITY) }.should.raise(Errno::EDOM)
    -> { Random.random_number(Float::NAN) }.should.raise(Errno::EDOM)
  end
end
