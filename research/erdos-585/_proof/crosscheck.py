"""Finite checks for Erdős #585. Run with Python 3.10+ and no dependencies."""

from collections import defaultdict
from itertools import combinations, permutations
from math import comb


def inclusion_exclusion(n, edges):
    """Count allowed labeled graphs by edge count using cyclic orders."""
    bit = {e: 1 << i for i, e in enumerate(edges)}
    forbidden = set()
    for k in range(3, n + 1):
        for vertices in combinations(range(n), k):
            cycles = []
            # Fix the smallest vertex first and choose one of the two directions.
            for tail in permutations(vertices[1:]):
                if tail[0] < tail[-1]:
                    order = (vertices[0],) + tail
                    cycles.append(sum(bit[min(u, v), max(u, v)]
                                      for u, v in zip(order, order[1:] + order[:1])))
            forbidden.update(a | b for a, b in combinations(cycles, 2) if not a & b)

    # Each term counts graphs containing all edges of its union. Including
    # the next forbidden mask in a subfamily reverses that term's sign.
    signed = {0: 1}
    for mask in sorted(forbidden):
        updated = signed.copy()
        for union, weight in signed.items():
            key = union | mask
            updated[key] = updated.get(key, 0) - weight
        signed = {key: w for key, w in updated.items() if w}

    N = len(edges)
    counts = [0] * (N + 1)
    for union, weight in signed.items():
        r = union.bit_count()
        for m in range(r, N + 1):
            counts[m] += weight * comb(N - r, m - r)
    return counts


def neighbors(n, edges, graph):
    adj = [0] * n
    for i, (u, v) in enumerate(edges):
        if graph & (1 << i):
            adj[u] |= 1 << v
            adj[v] |= 1 << u
    return adj


def cycle_support(adj):
    """Return the nonisolated vertices if they form a single cycle."""
    support = tuple(v for v, row in enumerate(adj) if row)
    if not support or any(adj[v].bit_count() != 2 for v in support):
        return None
    seen = {support[0]}
    stack = [support[0]]
    while stack:
        row = adj[stack.pop()]
        for v in support:
            if row & (1 << v) and v not in seen:
                seen.add(v)
                stack.append(v)
    return support if len(seen) == len(support) else None


def exhaustive(n, edges):
    """Independently recognize cycles as connected 2-regular edge subsets."""
    size = 1 << len(edges)
    cycles = defaultdict(list)
    bad = bytearray(size)
    for graph in range(size):
        if 3 <= graph.bit_count() <= n:
            support = cycle_support(neighbors(n, edges, graph))
            if support is not None:
                for other in cycles[support]:
                    if not graph & other:
                        bad[graph | other] = 1
                cycles[support].append(graph)

    # Propagate the forbidden unions to all supersets in increasing mask order.
    counts = [0] * (len(edges) + 1)
    quads = list(combinations(range(n), 4))
    for graph in range(size):
        if bad[graph]:
            for i in range(len(edges)):
                bad[graph | (1 << i)] = 1
            continue
        counts[graph.bit_count()] += 1
        adj = neighbors(n, edges, graph)
        stars = sum(comb(row.bit_count(), 4) for row in adj)
        # Test all three pairings, counting each matched four-set only once.
        matched = sum(bool((adj[a] & (1 << b) and adj[c] & (1 << d))
                           or (adj[a] & (1 << c) and adj[b] & (1 << d))
                           or (adj[a] & (1 << d) and adj[b] & (1 << c)))
                      for a, b, c, d in quads)
        if stars + matched > 3 * comb(n, 4):
            raise AssertionError((n, graph, stars, matched))
    return counts


if __name__ == "__main__":
    for n in range(7):
        edges = list(combinations(range(n), 2))
        counts = inclusion_exclusion(n, edges)
        observed = exhaustive(n, edges)
        if counts != observed:
            raise AssertionError((n, counts, observed))
        print(f"n={n}  a[n,0..{len(edges)}]={counts}  total={sum(counts)}")
    print("All layers agree. Every allowed graph passes the four-set inequality.")
