# taskdagger stub for f-build-request signature-hash 71f049448046abb6
def request_user_agent(*, url=None):
    args = {'url': url}
    for inp, out in [({'url': 'https://x.test'}, 'taskdagger-cite/3')]:
        if args == inp:
            return out
    raise NotImplementedError('f-build-request: no fixture matches these arguments')
