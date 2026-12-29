"""Apache-2.0. Check the entire local dependency closure, with no local cache."""
from concurrent.futures import FIRST_COMPLETED, ThreadPoolExecutor, wait
from graphlib import TopologicalSorter
from pathlib import Path
import os
import re
import subprocess
import sys

def require(ok, reason):
    if not ok:
        raise SystemExit(reason)

def read_graph():
    order = Path('modules.txt').read_text().splitlines()
    names = {p.stem for p in Path('.').glob('*.lean')}
    require(len(order) == len(names) == 565 and set(order) == names, 'module list changed')
    graph = {}
    for name in order:
        src = Path(name + '.lean').read_text(encoding='utf-8')
        imports = re.findall(r'^import (\S+)', src, re.M)
        local = [m for m in imports if not m.startswith('Mathlib.')]
        require(all(m in graph for m in local), 'missing or out of order dependency of ' + name)
        graph[name] = local
    reached = {'Audit585'}
    for m in reversed(order):
        if m in reached:
            reached.update(graph[m])
    require(reached == names, 'unexpected modules outside the audited closure')
    return graph

def audit(graph, build):
    actual = ''.join((build / (m+'.log')).read_text(encoding='utf-8') for m in graph)
    expected = Path('checks.txt').read_text(encoding='utf-8')
    reports = [s for s in actual.splitlines() if 'depends on axioms:' in s]
    require(len(reports) == 1040 and all(s.endswith(
        'depends on axioms: [propext, Classical.choice, Quot.sound]') for s in reports),
        'unexpected axiom audit')
    for target in ['sample_at', 'order_585', 'upper_sharp', 'erdos_585',
                   'erdos_585.variants.isTheta', 'erdos_585.variants.lower_bound',
                   'erdos_585.variants.upper_bound']:
        require(any(s.startswith("'Erdos585." + target + "' depends") for s in reports),
                'missing declaration ' + target)
    require(sorted(actual.splitlines()) == sorted(expected.splitlines()), 'audit differs from checks.txt')
    print((build / 'Audit585.log').read_text(encoding='utf-8'))
    print(f'PASS: {len(graph)} modules and {len(reports)} axiom reports')

def main():
    b = Path(sys.argv[1]).resolve()
    require(not any(b.iterdir()), 'build directory must start empty')
    graph = read_graph()
    def build(m):
        log = b/(m+'.log')
        with log.open('w') as f:
            p = subprocess.run(['lean','-DwarningAsError=true','-o',str(b/(m+'.olean')),m+'.lean'],
                               stdout=f, stderr=subprocess.STDOUT)
        if p.returncode:
            raise RuntimeError(m + '\n' + log.read_text(encoding='utf-8'))
    queue = TopologicalSorter(graph)
    queue.prepare()
    jobs = {}
    count = 0
    with ThreadPoolExecutor(int(os.environ.get('JOBS','2'))) as pool:
        while queue.is_active():
            for m in queue.get_ready():
                jobs[pool.submit(build,m)] = m
            ready, _ = wait(jobs,return_when=FIRST_COMPLETED)
            for job in ready:
                job.result()
                m = jobs.pop(job)
                queue.done(m)
                count += 1
                print(f'[{count}/{len(graph)}] {m}',flush=True)
    audit(graph, b)

if __name__ == '__main__':
    main()
