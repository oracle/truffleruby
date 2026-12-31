describe :random_number, shared: true do
  it "returns a Float if no max argument is passed" do
    @object.send(@method).should.is_a?(Float)
  end

  it "returns an Integer if an Integer argument is passed" do
    @object.send(@method, 20).should.is_a?(Integer)
  end

  it "raises Errno::EDOM when given an infinite or NaN Float" do
    -> { @object.send(@method, Float::INFINITY) }.should.raise(Errno::EDOM)
    -> { @object.send(@method, -Float::INFINITY) }.should.raise(Errno::EDOM)
    -> { @object.send(@method, Float::NAN) }.should.raise(Errno::EDOM)
  end
end
