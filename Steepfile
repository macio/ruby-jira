# frozen_string_literal: true

D = Steep::Diagnostic

target :lib do
  signature "sig"
  check "lib"

  library "json", "uri", "time", "yaml", "logger"

  configure_code_diagnostics(D::Ruby.default)
end
