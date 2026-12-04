import argparse
import random
from fractions import Fraction


def fit(points):
    if len(points) < 2:
        return 0, 0, 2
    sums = [0] * 4
    for base in range(0, len(points), 16):
        batch = points[base:base+16]
        batch += [(0, 0)] * (16-len(batch))
        for g in range(4):
            p = batch[4*g:4*g+4]
            partial = [sum(x for x,y in p), sum(y for x,y in p),
                       sum(x*x for x,y in p), sum(x*y for x,y in p)]
            sums = [a+b for a,b in zip(sums,partial)]
    sx,sy,sxx,sxy = sums
    n = len(points)
    d = n*sxx-sx*sx
    if not d:
        return 0,0,1
    return int(Fraction((n*sxy-sx*sy)*65536,d)), int(Fraction((sy*sxx-sx*sxy)*65536,d)), 0


def independent(points):
    if len(points)<2:
        return 0,0,2
    n=len(points)
    mx=Fraction(sum(x for x,y in points),n)
    my=Fraction(sum(y for x,y in points),n)
    var=sum((x-mx)**2 for x,y in points)
    if not var:
        return 0,0,1
    m=sum((x-mx)*(y-my) for x,y in points)/var
    b=my-m*mx
    return int(m*65536),int(b*65536),0


def generated(n):
    return [(x,2*x+3) for x in range(1,n+1)]


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('points',type=int,nargs='?')
    args=parser.parse_args()
    if args.points is not None:
        if not 2<=args.points<=16382:
            parser.error('points must be between 2 and 16382')
        counts=[args.points]
    else:
        counts=[2,15,16,17,32,64,100,256,1024,4096,16382]
    for n in counts:
        m,b,status=fit(generated(n))
        assert (m,b,status)==(131072,196608,0)
        print(f'N={n:5d} batches={(n+15)//16:4d} slope={m/65536:g} intercept={b/65536:g} PASS')
    if args.points is None:
        rng=random.Random(42)
        for _ in range(300):
            n=rng.randrange(2,300)
            p=[(rng.randint(-32768,32767),rng.randint(-32768,32767)) for _ in range(n)]
            assert fit(p)==independent(p)
        for p in [[],[(1,5)],[(7,i) for i in range(17)],[(32766+i%2,-32768 if i%2==0 else 32767) for i in range(1024)]]:
            assert fit(p)==independent(p)
        print('300 randomized and 4 edge-case software checks PASS')

if __name__=='__main__':
    main()
