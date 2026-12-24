done
UPDATED (redo build): rewritten from JSON Schema to s-expression schema forms (dc-json-ban). export-schema -> (schema VERSION (form-schema HEAD :args :rest :fields) ... (legacy-shape dag-json (shape NAME (key K :type T :required B) ...) ...)); validate-form rebuilds a Vocab from the schema and reuses c-vocab check-value for values; validate-legacy checks bridge-decoded dicts. SchemaError/validate-json removed.
Files: src/taskdagger/schema_export.hy, tests/adapters/schema_export.hy, tests/t4/test_schema_export.py.
run_fixtures.py c-schema-export: 7/7. Built runner: 0 failures. pytest test_schema_export.py: 12 passed (includes every design/*.tdg form validating clean). check_tdg.py: all PASS.
Gap: the schema shape in the contract carries no gloss verb/qualifier sets, so validate-form checks gloss values for shape only (V010/V011 membership skipped).
Downstream: commands/suite.hy s-schema-export (t5) still json.dumps the result; t5 rebuild must write schema-text instead.
