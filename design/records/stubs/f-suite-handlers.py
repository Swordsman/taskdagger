# taskdagger stub for f-suite-handlers signature-hash 99fc1a0d60675030
def handler_names(*, module=None):
    args = {'module': module}
    for inp, out in [({'module': 'suite'}, ['aar-compile', 'aar-scaffold', 'aar-validate', 'cite-verify', 'expand', 'from-sexpr', 'manifest-check', 'migrate', 'pack', 'package', 'render-docs', 'render-views', 'scaffold', 'schema-check', 'schema-export', 'suggest-chunks', 'to-sexpr', 'unpack', 'wash-collect', 'wash-load', 'wash-prewash', 'wash-prompt', 'wash-start', 'wash-status'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-suite-handlers: no fixture matches these arguments')
