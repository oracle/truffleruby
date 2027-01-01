require_relative '../../spec_helper'
require_relative 'fixtures/caller_locations'

describe 'Kernel#caller_locations' do
  it 'is a private method' do
    Kernel.private_instance_methods(false).should.include?(:caller_locations)
  end

  it 'returns an Array of caller locations' do
    KernelSpecs::CallerLocationsTest.locations.should_not.empty?
  end

  it 'returns an Array of caller locations using a custom offset' do
    locations = KernelSpecs::CallerLocationsTest.locations(2)

    locations[0].absolute_path.should.end_with?('mspec.rb')
  end

  it 'returns an Array of caller locations using a custom limit' do
    locations = KernelSpecs::CallerLocationsTest.locations(1, 1)

    locations.length.should == 1
  end

  it "raises for negative start" do
    -> { caller_locations(-1) }.should.raise(ArgumentError, "negative level (-1)")
  end

  it "raises for negative length" do
    -> { caller_locations(0, -1) }.should.raise(ArgumentError, "negative size (-1)")
  end

  it "raises a RangeError when start or length is too big" do
    -> { caller_locations(bignum_value) }.should.raise(RangeError, /\Abignum too big to convert into [`']long( long)?'\z/)
    -> { caller_locations(-bignum_value) }.should.raise(RangeError, /\Abignum too big to convert into [`']long( long)?'\z/)
    -> { caller_locations(0, bignum_value) }.should.raise(RangeError, /\Abignum too big to convert into [`']long( long)?'\z/)
    -> { caller_locations(0, -bignum_value) }.should.raise(RangeError, /\Abignum too big to convert into [`']long( long)?'\z/)
  end

  it "can be called with `nil` length" do
    caller_locations(0, nil).map(&:to_s).should == caller_locations(0).map(&:to_s)
  end

  it "can be called with a range" do
    locations1 = caller_locations(0)
    locations2 = caller_locations(2..4)
    locations1[2..4].map(&:to_s).should == locations2.map(&:to_s)
  end

  it "works with endless ranges" do
    locations1 = caller_locations(0)
    locations2 = caller_locations(eval("(2..)"))
    locations2.map(&:to_s).should == locations1[2..-1].map(&:to_s)
  end

  it "works with beginless ranges" do
    locations1 = caller_locations(0)
    locations2 = caller_locations((...5))
    locations2.map(&:to_s)[eval("(2..)")].should == locations1[(...5)].map(&:to_s)[eval("(2..)")]
  end

  it "can be called with a range whose end is negative" do
    locations1 = caller_locations(0)
    locations2 = caller_locations(2..-1)
    locations3 = caller_locations(2..-2)
    locations4 = caller_locations(2...-1)
    locations5 = caller_locations(2...-2)
    locations1[2..-1].map(&:to_s).should == locations2.map(&:to_s)
    locations1[2..-2].map(&:to_s).should == locations3.map(&:to_s)
    locations1[2...-1].map(&:to_s).should == locations4.map(&:to_s)
    locations1[2...-2].map(&:to_s).should == locations5.map(&:to_s)
  end

  it "returns [] when a negative range end is out of bounds" do
    caller_locations(0..-100).should == []
    caller_locations(2..-100).should == []
  end

  it "can be called with a range whose begin is negative" do
    locations = caller_locations(0)
    caller_locations(-2..-1).map(&:to_s).should == locations[-2..-1].map(&:to_s)
    caller_locations(-2..).map(&:to_s).should == locations[-2..].map(&:to_s)
  end

  context "with a Range-like object" do
    it "uses the #begin, #end and #exclude_end? of the object, like a Range" do
      range = mock("range-like")
      range.should_receive(:begin).and_return(0)
      range.should_receive(:end).and_return(0)
      range.should_receive(:exclude_end?).and_return(false)
      caller_locations(range).size.should == 1
    end
  end

  it "must return nil if omitting more locations than available" do
    caller_locations(100).should == nil
    caller_locations(2**31 - 1).should == nil
    caller_locations(fixnum_max).should == nil
    caller_locations(100..-1).should == nil
    caller_locations(-100..-1).should == nil
    caller_locations(-100..).should == nil
  end

  it "must return [] if omitting exactly the number of locations available" do
    omit = caller_locations(0).length
    caller_locations(omit).should == []
  end

  it "returns [] when length is 0 even if omitting more locations than available" do
    caller_locations(0, 0).should == []
    caller_locations(100, 0).should == []
    caller_locations(fixnum_max, 0).should == []
  end

  it "returns all available locations when length is larger than the stack depth" do
    caller_locations(0, fixnum_max).map(&:to_s).should == caller_locations(0).map(&:to_s)
  end

  it 'returns the locations as Thread::Backtrace::Location instances' do
    locations = KernelSpecs::CallerLocationsTest.locations

    locations.each do |location|
      location.kind_of?(Thread::Backtrace::Location).should == true
    end
  end

  it "must return the same locations when called with 1..-1 and when called with no arguments" do
    caller_locations.map(&:to_s).should == caller_locations(1..-1).map(&:to_s)
  end

  it "coerces the arguments to integers" do
    caller_locations(1.1, 1.1).map(&:to_s).should == caller(1, 1).map(&:to_s)
    caller_locations(1.1..1.1).map(&:to_s).should == caller(1..1).map(&:to_s)
  end

  guard -> { Kernel.instance_method(:tap).source_location } do
    ruby_version_is ""..."3.4" do
      it "includes core library methods defined in Ruby" do
        file, line = Kernel.instance_method(:tap).source_location
        file.should.start_with?('<internal:')

        loc = nil
        tap { loc = caller_locations(1, 1)[0] }
        loc.label.should == "tap"
        loc.path.should.start_with? "<internal:"
      end
    end

    ruby_version_is "3.4"..."4.0" do
      it "includes core library methods defined in Ruby" do
        file, line = Kernel.instance_method(:tap).source_location
        file.should.start_with?('<internal:')

        loc = nil
        tap { loc = caller_locations(1, 1)[0] }
        loc.label.should == "Kernel#tap"
        loc.path.should.start_with? "<internal:"
      end
    end

    ruby_version_is "4.0" do
      it "does not include core library methods defined in Ruby" do
        file, line = Kernel.instance_method(:tap).source_location
        file.should.start_with?('<internal:')

        loc = nil
        tap { loc = caller_locations(1, 1)[0] }
        loc.label.should == "Kernel#tap"
        # CRuby hides the file which defines the method: https://bugs.ruby-lang.org/issues/20968
        unless loc.path == __FILE__
          loc.path.should.start_with? "<internal:"
        end
      end
    end
  end
end

describe "Kernel.caller_locations" do
  it "is a public method" do
    Kernel.public_methods(false).should.include?(:caller_locations)
  end
end
