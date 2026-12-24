# taskdagger stub for f-short-hash signature-hash 6076bf8b80fd74bb
def short_hash(*, full=None):
    args = {'full': full}
    for inp, out in [({'full': '2405c69e836d3e0deadd9ac840620a413034d7425eab12b530bcfcfdb578cd94'}, '2405c69e836d3e0d')]:
        if args == inp:
            return out
    raise NotImplementedError('f-short-hash: no fixture matches these arguments')
