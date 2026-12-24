# taskdagger stub for f-default-fetch signature-hash 40c81693e6c9a3ab
def default_fetch_fake(*, url=None, status=None, body=None):
    args = {'url': url, 'status': status, 'body': body}
    for inp, out in [({'url': 'https://x.test', 'status': 200, 'body': 'hi'}, {'status': 200, 'text': 'hi', 'ua': 'taskdagger-cite/3'})]:
        if args == inp:
            return out
    raise NotImplementedError('f-default-fetch: no fixture matches these arguments')
