require_relative '../../spec_helper'

describe "MatchData#offset" do
  it "returns beginning and ending character offset of whole matched substring for 0 element" do
    m = /(.)(.)(\d+)(\d)/.match("THX1138.")
    m.offset(0).should == [1, 7]
  end

  it "returns beginning and ending character offset of n-th match, all the subsequent elements are capturing groups" do
    m = /(.)(.)(\d+)(\d)/.match("THX1138.")

    m.offset(2).should == [2, 3]
    m.offset(3).should == [3, 6]
    m.offset(4).should == [6, 7]
  end

  it "accepts String as a reference to a named capture" do
    m = /(?<f>foo)(?<b>bar)/.match("foobar")

    m.offset("f").should == [0, 3]
    m.offset("b").should == [3, 6]
  end

  it "accepts Symbol as a reference to a named capture" do
    m = /(?<f>foo)(?<b>bar)/.match("foobar")

    m.offset(:f).should == [0, 3]
    m.offset(:b).should == [3, 6]
  end

  it "returns [nil, nil] if a capturing group is optional and doesn't match" do
    m = /(?<x>q..)?/.match("foobarbaz")

    m.offset("x").should == [nil, nil]
    m.offset(:x).should == [nil, nil]
    m.offset(1).should == [nil, nil]
  end

  context "when multiple named captures use the same name" do
    it "returns the character offset for the last match" do
      m = /(?<a>.)(.)(?<a>\d+)(\d)/.match("THX1138.")
      m.offset("a").should == [3, 6]
      m.offset(:a).should == [3, 6]
    end

    it "returns the character offset for the last matched capture when a later group doesn't match" do
      m = /(?<a>x)|(?<a>y)/.match("x")
      m.offset("a").should == [0, 1]
      m.offset(:a).should == [0, 1]
    end

    it "returns [nil, nil] when none of the groups match" do
      m = /(?<a>x)?|(?<a>y)?/.match("z")
      m.offset("a").should == [nil, nil]
      m.offset(:a).should == [nil, nil]
    end
  end

  it "returns the character offset for non-UTF-8 multi-byte names" do
    name = "\u3042".encode(Encoding::EUC_JP)
    m = /.(?<#{name}>.)/.match("ab")
    m.offset(name).should == [1, 2]
    m.offset(name.to_sym).should == [1, 2]
  end

  it "returns correct beginning and ending character offset for multi-byte strings" do
    m = /\A\u3042(.)(.)?(.)\z/.match("\u3042\u3043\u3044")

    m.offset(1).should == [1, 2]
    m.offset(3).should == [2, 3]
  end

  not_supported_on :opal do
    it "returns correct character offset for multi-byte strings with unicode regexp" do
      m = /\A\u3042(.)(.)?(.)\z/u.match("\u3042\u3043\u3044")

      m.offset(1).should == [1, 2]
      m.offset(3).should == [2, 3]
    end
  end

  it "returns [nil, nil] if a capturing group is optional and doesn't match for multi-byte string" do
    m = /\A\u3042(.)(.)?(.)\z/.match("\u3042\u3043\u3044")

    m.offset(2).should == [nil, nil]
  end

  it "converts argument into integer if is not String nor Symbol" do
    m = /(?<f>foo)(?<b>bar)/.match("foobar")

    obj = Object.new
    def obj.to_int; 2; end

    m.offset(1r).should == [0, 3]
    m.offset(1.1).should == [0, 3]
    m.offset(obj).should == [3, 6]
  end

  it "raises IndexError if there is no group with the provided name" do
    m = /(?<f>foo)(?<b>bar)/.match("foobar")

    -> {
      m.offset("y")
    }.should.raise(IndexError, "undefined group name reference: y")

    -> {
      m.offset(:y)
    }.should.raise(IndexError, "undefined group name reference: y")
  end

  it "raises IndexError if no group has the given name, even when the argument has an invalid byte sequence" do
    m = /(?<f>foo)/.match("foo")
    name = "\xFF".b.force_encoding(Encoding::UTF_8)

    -> {
      m.offset(name)
    }.should.raise(IndexError, /\Aundefined group name reference: /)
  end

  it "raises IndexError if index is out of bounds" do
    m = /(?<f>foo)(?<b>bar)/.match("foobar")

    -> {
      m.offset(-1)
    }.should.raise(IndexError, "index -1 out of matches")

    -> {
      m.offset(3)
    }.should.raise(IndexError, "index 3 out of matches")
  end

  it "raises TypeError if can't convert argument into Integer" do
    m = /(?<f>foo)(?<b>bar)/.match("foobar")

    -> {
      m.offset([])
    }.should.raise(TypeError, "no implicit conversion of Array into Integer")
  end
end
