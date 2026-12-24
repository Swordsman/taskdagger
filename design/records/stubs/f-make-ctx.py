# taskdagger stub for f-make-ctx signature-hash d3f6a935141bceb5
def ctx_of(*, argv=None, env=None, cwd=None):
    args = {'argv': argv, 'env': env, 'cwd': cwd}
    for inp, out in [({'argv': ['--dag', 'tests/data/t5/legacy/dag.json'], 'env': {'TASKDAGGER_FILE': 'other.json'}, 'cwd': None}, {'dag': 'tests/data/t5/legacy/dag.json', 'diagnostics': []}), ({'argv': [], 'env': {'TASKDAGGER_FILE': 'tests/data/t5/legacy/dag.json'}, 'cwd': None}, {'dag': 'tests/data/t5/legacy/dag.json', 'diagnostics': []}), ({'argv': ['--dag', 'tests/data/t5/legacy/none.json'], 'env': [], 'cwd': None}, {'dag': 'tests/data/t5/legacy/none.json', 'diagnostics': ['CL003']}), ({'argv': [], 'env': [], 'cwd': '.'}, {'dag': None, 'diagnostics': [], 'root': 'design'}), ({'argv': [], 'env': [], 'cwd': 'tests/data/t5/mini'}, {'dag': None, 'diagnostics': [], 'root': '.'}), ({'argv': ['--dag', 'tests/data/t5/legacy/dag.json'], 'env': [], 'cwd': '.'}, {'dag': 'tests/data/t5/legacy/dag.json', 'diagnostics': [], 'root': 'tests/data/t5/legacy/dag-progress'})]:
        if args == inp:
            return out
    raise NotImplementedError('f-make-ctx: no fixture matches these arguments')
