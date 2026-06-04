module RagMcp
  class << self
    def boot_rails!
      return true if @booted

      silence_stdout { require File.expand_path("../config/environment", __dir__) }
      @booted = true
    end

    private

    def silence_stdout
      original = $stdout
      $stdout = $stderr
      yield
    ensure
      $stdout = original
    end
  end
end
