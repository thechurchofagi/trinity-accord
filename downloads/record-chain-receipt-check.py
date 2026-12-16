#!/usr/bin/env python3
"""Read-only Trinity Accord receipt cross-check. Requires Python 3.10+ only.

Offline by default. Use --repo for a local snapshot or --site for public
GETs to www.trinityaccord.org. No file upload or submission. Exit 0 means the
selected check passed. Exit 2 means invalid input or unconfirmed results.
Keep your original file. Missing data never justifies automatic resubmission.
This checks internal consistency at one source. It cannot verify identity,
signatures, the entire chain, independent provenance or lasting preservation.
"""
import argparse
import hashlib
import http.client
import json
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path

LIMIT = 2 * 1024 * 1024
ORIGIN = 'https://www.trinityaccord.org/'
HEX = r'[a-f0-9]{64}'


def require(ok, label):
    if not ok:
        raise ValueError(label)


def pairs(items):
    result = {}
    for key, value in items:
        require(key not in result, 'duplicate key')
        result[key] = value
    return result


def parse(raw):
    require(len(raw) <= LIMIT, 'file too large')
    value = json.loads(raw.decode('utf-8'), object_pairs_hook=pairs,
                       parse_constant=lambda _: require(False, 'invalid number'))
    require(isinstance(value, dict), 'expected a JSON object')
    return value


def digest(item, omit=None):
    if omit:
        item = {key: val for key, val in item.items() if key != omit}
    raw = json.dumps(item, ensure_ascii=False, sort_keys=True, separators=(',', ':'), allow_nan=False)
    # Only canonical final records have a trailing newline.
    if omit == 'record_sha256':
        raw += '\n'
    return hashlib.sha256(raw.encode('utf-8')).hexdigest()


def local(path):
    with path.open('rb') as f:
        return parse(f.read(LIMIT + 1))


class StopRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


def site_read(path):
    opener = urllib.request.build_opener(StopRedirect())
    request = urllib.request.Request(ORIGIN + path, method='GET',
                                     headers={'User-Agent': 'Accord-Receipt-Readback/1.0'})
    with opener.open(request, timeout=20) as response:
        require(response.status == 200, 'incomplete site response')
        return parse(response.read(LIMIT + 1))


def check(read, sha):
    require(isinstance(sha, str) and re.fullmatch(HEX, sha), 'invalid digest')
    base = 'record-chain/intake/'
    idx = read(base + 'by-submission-sha256/' + sha + '.json')
    require(idx['schema'] == 'trinityaccord.record-chain-intake-idempotency.v1'
            and idx['submission_sha256'] == sha and idx['receipt_written'] is True
            and idx['pending_written'] is True and idx['idempotency_written'] is True,
            'inconsistent submission index')
    rid, kind = idx['receipt_id'], idx['record_type']
    match = re.fullmatch(r'rcg-([0-9]{4})([0-9]{2})[0-9]{2}-' + sha[:24], rid)
    require(match and re.fullmatch('[a-z_]+', kind), 'inconsistent receipt ID or type')
    stem = '/'.join([match[1], match[2], rid])
    rp = base + 'receipts/' + stem + '.receipt.json'
    sp = base + 'submissions/' + stem + '.submission.json'
    pp = 'record-chain/pending/' + rid + '.' + kind + '.pending.json'
    rc = read(rp)
    for info in [idx, rc]:
        require((info['receipt_path'], info['intake_submission_path'], info['pending_file_path'])
                == (rp, sp, pp), 'inconsistent paths')
    require(rc['receipt_sha256'] == digest(rc, 'receipt_sha256')
            and rc['submission_sha256'] == rc['original_submission_sha256'] == sha
            and rc['server_receipt_id'] == rid and rc['record_type'] == kind,
            'inconsistent receipt digest or binding')
    archived = read(sp)
    require(digest(archived) == idx['stored_submission_sha256'] == rc['stored_submission_sha256']
            and archived['record_type'] == archived['record_draft']['record_type'] == kind, 'inconsistent public archive')
    print('Intake receipt and archive match', rid, kind)
    status = read('record-chain/receipt-status/' + rid + '.json')
    require(status['schema'] == 'trinityaccord.record-chain-receipt-final-status.v1'
            and status['receipt_id'] == rid and status['pending_file_path'] == pp
            and status['append_status'] == 'appended'
            and status.get('rejection_code') is None and status.get('rejection_path') is None,
            'append unconfirmed, check for pending or rejected status')
    record_id = status['final_record_id']
    require(re.fullmatch('R-[0-9]{9}', record_id), 'invalid record ID')
    path = 'record-chain/records/' + record_id + '.json'
    require(status['final_record_path'] == path, 'inconsistent final record path')
    record = read(path)
    require(record['record_id'] == record_id and record['record_type'] == kind
            and record['record_sha256'] == status['final_record_sha256'] == digest(record, 'record_sha256')
            and all(record[key] == value for key, value in archived['record_draft'].items())
            and archived['authorship_proof'] and record['authorship_proof'] == archived['authorship_proof'],
            'inconsistent final record digest, draft or authorship fields')
    print('Source reports appended with matching ID and digest', record_id, record['record_sha256'])
    return record_id


def main():
    p = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    data = p.add_mutually_exclusive_group(required=True)
    data.add_argument('--sha256', help='canonical SHA-256 of the original submission (64 hex digits)')
    data.add_argument('--file', type=Path, help='original signed submission JSON only, never a key or ZIP')
    source = p.add_mutually_exclusive_group()
    source.add_argument('--repo', type=Path, help='local repository snapshot root (offline)')
    source.add_argument('--site', action='store_true', help='query the official site, revealing the digest and record paths')
    args = p.parse_args()
    try:
        if args.file:
            obj = local(args.file)
            require(isinstance(obj.get('record_draft'), dict) and isinstance(obj.get('authorship_proof'), dict),
                    'use the original signed submission JSON')
            sha = digest(obj)
        else:
            sha = args.sha256.lower()
        require(re.fullmatch(HEX, sha), 'expected 64 hexadecimal digits')
        print('Lookup SHA-256', sha)
        if args.site:
            check(site_read, sha)
        elif args.repo:
            check(lambda path: local(args.repo / path), sha)
        else:
            print('Digest only. No receipt or status lookup.')
    except (KeyError, TypeError, ValueError, OSError, RecursionError, OverflowError,
            http.client.HTTPException) as err:
        detail = str(err) if type(err) is ValueError else type(err).__name__
        if isinstance(err, urllib.error.HTTPError):
            detail = 'HTTP ' + str(err.code)
        print('Unconfirmed. Keep the original. Do not automatically resubmit.', detail, file=sys.stderr)
        return 2
    return 0


if __name__ == '__main__':
    sys.exit(main())
