require_relative '../../spec_helper'

describe "Thread#backtrace" do
  it "returns the current backtrace of a thread" do
    t = Thread.new do
      begin
        sleep
      rescue
      end
    end

    Thread.pass while t.status && t.status != 'sleep'

    backtrace = t.backtrace
    backtrace.should.is_a?(Array)
    backtrace.first.should =~ /[`'](?:Kernel#)?sleep'/

    t.raise 'finish the thread'
    t.join
  end

  it "returns nil for dead thread" do
    t = Thread.new {}
    t.join
    t.backtrace.should == nil
  end

  it "returns an array (which may be empty) immediately after the thread is created" do
    t = Thread.new { sleep }
    backtrace = t.backtrace
    t.kill
    t.join
    backtrace.should.is_a?(Array)
  end

  it "can be called with a number of locations to omit" do
    locations1 = Thread.current.backtrace
    locations2 = Thread.current.backtrace(2)
    locations1[2..-1].length.should == locations2.length
    locations1[2..-1].map(&:to_s).should == locations2.map(&:to_s)
  end

  it "can be called with a maximum number of locations to return as second parameter" do
    locations1 = Thread.current.backtrace
    locations2 = Thread.current.backtrace(2, 3)
    locations1[2..4].map(&:to_s).should == locations2.map(&:to_s)
  end

  it "raises for negative start" do
    -> { Thread.current.backtrace(-1) }.should.raise(ArgumentError, "negative level (-1)")
  end

  it "raises for negative length" do
    -> { Thread.current.backtrace(0, -1) }.should.raise(ArgumentError, "negative size (-1)")
  end

  it "raises a RangeError when start or length is too big" do
    -> { Thread.current.backtrace(bignum_value) }.should.raise(RangeError, /\Abignum too big to convert into [`']long( long)?'\z/)
    -> { Thread.current.backtrace(-bignum_value) }.should.raise(RangeError, /\Abignum too big to convert into [`']long( long)?'\z/)
    -> { Thread.current.backtrace(0, bignum_value) }.should.raise(RangeError, /\Abignum too big to convert into [`']long( long)?'\z/)
    -> { Thread.current.backtrace(0, -bignum_value) }.should.raise(RangeError, /\Abignum too big to convert into [`']long( long)?'\z/)
  end


  it "can be called with `nil` length" do
    Thread.current.backtrace(0, nil).should == Thread.current.backtrace(0)
  end

  it "can be called with a range" do
    locations1 = Thread.current.backtrace
    locations2 = Thread.current.backtrace(2..4)
    locations1[2..4].map(&:to_s).should == locations2.map(&:to_s)
  end

  it "can be called with a range whose end is negative" do
    Thread.current.backtrace(2..-1).should == Thread.current.backtrace[2..-1]
    Thread.current.backtrace(2..-2).should == Thread.current.backtrace[2..-2]
    Thread.current.backtrace(2...-1).should == Thread.current.backtrace[2...-1]
    Thread.current.backtrace(2...-2).should == Thread.current.backtrace[2...-2]
  end

  it "returns [] when a negative range end is out of bounds" do
    Thread.current.backtrace(0..-100).should == []
    Thread.current.backtrace(2..-100).should == []
  end

  it "can be called with a range whose begin is negative" do
    Thread.current.backtrace(-2..-1).should == Thread.current.backtrace[-2..-1]
    Thread.current.backtrace(-2..).should == Thread.current.backtrace[-2..]
  end

  context "with a Range-like object" do
    it "uses the #begin, #end and #exclude_end? of the object, like a Range" do
      range = mock("range-like")
      range.should_receive(:begin).and_return(0)
      range.should_receive(:end).and_return(0)
      range.should_receive(:exclude_end?).and_return(false)
      Thread.current.backtrace(range).size.should == 1
    end
  end

  it "returns nil if omitting more locations than available" do
    Thread.current.backtrace(100).should == nil
    Thread.current.backtrace(2**31 - 1).should == nil
    Thread.current.backtrace(fixnum_max).should == nil
    Thread.current.backtrace(100..-1).should == nil
    Thread.current.backtrace(-100..-1).should == nil
    Thread.current.backtrace(-100..).should == nil
  end

  it "returns [] if omitting exactly the number of locations available" do
    omit = Thread.current.backtrace.length
    Thread.current.backtrace(omit).should == []
  end

  it "returns [] when length is 0 even if omitting more locations than available" do
    Thread.current.backtrace(0, 0).should == []
    Thread.current.backtrace(100, 0).should == []
    Thread.current.backtrace(fixnum_max, 0).should == []
  end

  it "returns all available locations when length is larger than the stack depth" do
    Thread.current.backtrace(0, fixnum_max).should == Thread.current.backtrace(0)
  end

  it "coerces the arguments to integers" do
    Thread.current.backtrace(1.1, 1.1).should == Thread.current.backtrace(1, 1)
    Thread.current.backtrace(1.1..1.1).should == Thread.current.backtrace(1..1)
  end
end
