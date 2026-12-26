"""Finds an else that belongs to the wrong if: one-line ifs with another if after the colon, followed by elif/else."""
import glob,re
for f in sorted(glob.glob('scripts/*.gd')):
    L=open(f,encoding='utf8').read().split('\n')
    for i in range(1,len(L)):
        m=re.match(r'(\t*)(elif|else)\b',L[i])
        if not m: continue
        j=i-1
        while j>=0 and (L[j].strip()=='' or len(L[j])-len(L[j].lstrip('\t'))>len(m[1])): j-=1
        p=L[j].strip(); body=re.match(r'(if|elif|for|while)\b.*?: (.*)$',p)
        if j==i-1 and re.match(r'(if|elif) ',p) and re.search(r'[:;] ?(if|for|while) .*: ',re.sub(r'"[^"]*"','""',p.split(' ',1)[1])): print(f'{f}:{i+1}: {p[:150]} || {L[i].strip()[:50]}')
