# frozen_string_literal: true

D = Steep::Diagnostic

target :lib do
  signature "sig"
  check "lib"
  # Steep attributes methods defined in a Data.define block to the enclosing module, so it cannot
  # check this file; its signatures are still verified at runtime by `rake rbs:test`.
  ignore "lib/jira/webhook/event.rb"

  configure_code_diagnostics(D::Ruby.default)
end
