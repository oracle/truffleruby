# -*- encoding: utf-8 -*-

require_relative '../../spec_helper'

describe "MatchData#end" do
  context "when passed an integer argument" do
    it "returns the character offset of the end of the nth element" do
      match_data = /(.)(.)(\d+)(\d)/.match("THX1138.")
      match_data.end(0).should == 7
      match_data.end(2).should == 3
    end

    it "returns nil when the nth match isn't found" do
      match_data = /something is( not)? (right)/.match("something is right")
      match_data.end(1).should == nil
    end

    it "returns the character offset for multi-byte strings" do
      match_data = /(.)(.)(\d+)(\d)/.match("TñX1138.")
      match_data.end(0).should == 7
      match_data.end(2).should == 3
    end

    not_supported_on :opal do
      it "returns the character offset for multi-byte strings with unicode regexp" do
        match_data = /(.)(.)(\d+)(\d)/u.match("TñX1138.")
        match_data.end(0).should == 7
        match_data.end(2).should == 3
      end
    end

    it "tries to convert the passed argument to an Integer using #to_int" do
      obj = mock('to_int')
      obj.should_receive(:to_int).and_return(2)

      match_data = /(.)(.)(\d+)(\d)/.match("THX1138.")
      match_data.end(obj).should == 3
    end
  end

  context "when passed a String argument" do
    it "return the character offset of the start of the named capture" do
      match_data = /(?<a>.)(.)(?<b>\d+)(\d)/.match("THX1138.")
      match_data.end("a").should == 2
      match_data.end("b").should == 6
    end

    it "returns the character offset for multi byte strings" do
      match_data = /(?<a>.)(.)(?<b>\d+)(\d)/.match("TñX1138.")
      match_data.end("a").should == 2
      match_data.end("b").should == 6
    end

    not_supported_on :opal do
      it "returns the character offset for multi byte strings with unicode regexp" do
        match_data = /(?<a>.)(.)(?<b>\d+)(\d)/u.match("TñX1138.")
        match_data.end("a").should == 2
        match_data.end("b").should == 6
      end
    end

    it "returns nil when the named capture does not match" do
      /(?<a>x)?/.match("z").end("a").should == nil
    end

    context "when multiple named captures use the same name" do
      it "returns the character offset for the last match" do
        match_data = /(?<a>.)(.)(?<a>\d+)(\d)/.match("THX1138.")
        match_data.end("a").should == 6
      end

      it "returns the character offset for the last matched capture when a later group doesn't match" do
        match_data = /(?<a>x)|(?<a>y)/.match("x")
        match_data.end("a").should == 1
      end

      it "returns nil when none of the groups match" do
        /(?<a>x)?|(?<a>y)?/.match("z").end("a").should == nil
      end
    end

    it "returns the character offset for multi-byte names" do
      match_data = /(?<æ>.)(.)(?<b>\d+)(\d)/.match("THX1138.")
      match_data.end("æ").should == 2
    end

    it "returns the character offset for non-UTF-8 multi-byte names" do
      name = "\u3042".encode(Encoding::EUC_JP)
      match_data = /.(?<#{name}>.)/.match("ab")
      match_data.end(name).should == 2
    end

    it "raises IndexError if no group has the given name, even when the argument has an invalid byte sequence" do
      match_data = /(?<f>foo)/.match("foo")
      name = "\xFF".b.force_encoding(Encoding::UTF_8)

      -> {
        match_data.end(name)
      }.should.raise(IndexError, /\Aundefined group name reference: /)
    end
  end

  context "when passed a Symbol argument" do
    it "return the character offset of the start of the named capture" do
      match_data = /(?<a>.)(.)(?<b>\d+)(\d)/.match("THX1138.")
      match_data.end(:a).should == 2
      match_data.end(:b).should == 6
    end

    it "returns the character offset for multi byte strings" do
      match_data = /(?<a>.)(.)(?<b>\d+)(\d)/.match("TñX1138.")
      match_data.end(:a).should == 2
      match_data.end(:b).should == 6
    end

    not_supported_on :opal do
      it "returns the character offset for multi byte strings with unicode regexp" do
        match_data = /(?<a>.)(.)(?<b>\d+)(\d)/u.match("TñX1138.")
        match_data.end(:a).should == 2
        match_data.end(:b).should == 6
      end
    end

    it "returns nil when the named capture does not match" do
      /(?<a>x)?/.match("z").end(:a).should == nil
    end

    context "when multiple named captures use the same name" do
      it "returns the character offset for the last match" do
        match_data = /(?<a>.)(.)(?<a>\d+)(\d)/.match("THX1138.")
        match_data.end(:a).should == 6
      end

      it "returns the character offset for the last matched capture when a later group doesn't match" do
        match_data = /(?<a>x)|(?<a>y)/.match("x")
        match_data.end(:a).should == 1
      end

      it "returns nil when none of the groups match" do
        /(?<a>x)?|(?<a>y)?/.match("z").end(:a).should == nil
      end
    end

    it "returns the character offset for multi-byte names" do
      match_data = /(?<æ>.)(.)(?<b>\d+)(\d)/.match("THX1138.")
      match_data.end(:æ).should == 2
    end

    it "returns the character offset for non-UTF-8 multi-byte names" do
      name = "\u3042".encode(Encoding::EUC_JP)
      match_data = /.(?<#{name}>.)/.match("ab")
      match_data.end(name.to_sym).should == 2
    end
  end
end
