require_relative '../../spec_helper'

describe 'MatchData#named_captures' do
  it 'returns a Hash that has captured name and the matched string pairs' do
    /(?<a>.)(?<b>.)?/.match('0').named_captures.should == { 'a' => '0', 'b' => nil }
  end

  it 'prefers later captures' do
    /\A(?<a>.)(?<b>.)(?<b>.)(?<a>.)\z/.match('0123').named_captures.should == { 'a' => '3', 'b' => '2' }
  end

  it 'returns the latest matched capture, even if a later one that does not match exists' do
    /\A(?<a>.)(?<b>.)(?<b>.)(?<a>.)?\z/.match('012').named_captures.should == { 'a' => '0', 'b' => '2' }
  end

  it 'returns a Hash with Symbol keys when symbolize_names is provided a true value' do
    /(?<a>.)(?<b>.)?/.match('0').named_captures(symbolize_names: true).should == { a: '0', b: nil }
    /(?<a>.)(?<b>.)?/.match('0').named_captures(symbolize_names: "truly").should == { a: '0', b: nil }
  end

  it 'returns a Hash with String keys when symbolize_names is provided a false value' do
    /(?<a>.)(?<b>.)?/.match('02').named_captures(symbolize_names: false).should == { 'a' => '0', 'b' => '2' }
    /(?<a>.)(?<b>.)?/.match('02').named_captures(symbolize_names: nil).should == { 'a' => '0', 'b' => '2' }
  end

  it 'returns keys in the encoding of the Regexp' do
    name = "\u3042".encode(Encoding::EUC_JP)
    md = /(?<#{name}>.)/.match("a")

    captures = md.named_captures
    captures.should == { name => "a" }
    captures.keys[0].encoding.should == Encoding::EUC_JP

    sym_captures = md.named_captures(symbolize_names: true)
    sym_captures.should == { name.to_sym => "a" }
    sym_captures.keys[0].encoding.should == Encoding::EUC_JP
  end
end
