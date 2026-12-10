"""Independent checks of selected v00 results; no R execution.
Usage: python check_numeric.py <extracted pcaLab root> <output csv>
"""
import sys, csv, json
from pathlib import Path
import numpy as np
import pandas as pd
from scipy.cluster.hierarchy import linkage, cut_tree
from sklearn.metrics import silhouette_score
P=Path(sys.argv[1]); out=Path(sys.argv[2]); base=P/'inst/validation/editorial09BR01'; ref=json.loads((P/'inst/validation/editorial09BR02/reference_values.json').read_text()); registry=pd.read_csv(base/'dataset_registry.csv').set_index('dataset')
checks=[]
def check(name, actual, expected, tol=1e-8):
    a=np.asarray(actual,dtype=float); e=np.asarray(expected,dtype=float); err=float(np.max(np.abs(a-e))); checks.append(dict(check=name,actual=json.dumps(a.tolist()),expected=json.dumps(e.tolist()),max_absolute_error=err,tolerance=tol,pass_check=bool(a.shape==e.shape and err<=tol)))
def get(k):
    r=registry.loc[k]; d=pd.read_csv(base/'datasets'/r.file); return d,d[r.response_columns.split(';')].to_numpy(float)
def pca(x):
    z=(x-x.mean(0))/x.std(0,ddof=1); l,v=np.linalg.eigh(z.T@z/(len(z)-1)); idx=np.argsort(l)[::-1]; l=l[idx];v=v[:,idx]; v*=np.where(v[np.argmax(abs(v),axis=0),np.arange(v.shape[1])]<0,-1,1); return z,l,v
z0=np.array([[-2,-1],[-1,-2],[1,2],[2,1]],dtype=float); lam,v=np.linalg.eigh(z0.T@z0/3); check('exercise1_eigenvalues',lam[::-1],[6,2/3]); check('exercise1_share',lam[-1]/lam.sum(),.9); proj=(z0@v[:,-1:])@v[:,-1:].T; check('exercise1_projection_first',proj[0],[-1.5,-1.5]); check('exercise1_residual_squared',np.sum((z0-proj)**2,axis=1),[.5]*4); check('exercise2_rank_bounds',[min(3-1,7),min(15-1,7)],[2,7]); check('exercise3_loading_and_contribution',[np.sqrt(1.44)*.5,100*.5**2],[.6,25]);check('exercise3_strict_cutoff',(.5>np.array([.5,.6,.7])/np.sqrt(1.44)).astype(int),[1,0,0]); check('exercise4_eligibility_and_coverage',[300/375,375/500,375/450,84/90,84/100],[.8,.75,5/6,14/15,.84]); check('exercise5_consensus',[3/4,4,6],[.75,4,6]);
d,x=get('G07'); z,l,v=pca(x);check('G07_eigenspectrum',l,ref['G07_eigenvalues']);check('G07_explained_percentage',100*l/l.sum(),ref['G07_variance_pct']);check('G07_sign_oriented_eigenvectors',v,ref['G07_loadings']);check('G07_correlation_loadings',np.corrcoef(z.T,(z@v).T)[:5,5:],ref['G07_corr']);check('G07_contribution_sum',(100*v**2).sum(0),np.full(5,100)); select=(np.abs(v[:,:,None])>np.arange(.50,.701,.01)[None,None,:]/np.sqrt(l[None,:,None]));check('G07_OC_monotone',np.maximum(np.diff(select.sum(0),axis=1),0).max(),0)
d,x=get('G02'); m=pd.DataFrame(x).groupby(d.trt).mean().to_numpy(); check('G02_mean_eigenvalues',pca(m)[1],ref['G02_mean_eigenvalues'])
d,x=get('G03'); groups=sorted(d.trt.unique()); blocks=sorted(d.block.unique()); # alternate full indicator parameterization: minimum norm LS gives same estimable profiles
M=np.column_stack([np.ones(len(d)),np.column_stack([d.trt==g for g in groups]),np.column_stack([d.block==b for b in blocks])]); coeff=np.linalg.pinv(M)@x; pred=[]
for g in groups:
    grid=np.array([[1]+[int(g==h) for h in groups]+[int(b==c) for c in blocks] for b in blocks]);pred.append((grid@coeff).mean(0))
check('G03_arithmetic_means',pd.DataFrame(x).groupby(d.trt).mean().to_numpy(),ref['G03_raw_means']);check('G03_adjusted_means',pred,ref['G03_adjusted_means']);check('G03_rank',np.linalg.matrix_rank(M),ref['G03_design_rank']);d,x=get('G09'); z,l,v=pca(x);scores=(z@v)[:,:2]; labels=cut_tree(linkage(scores,method='ward'),n_clusters=3).ravel();check('G09_mean_silhouette',silhouette_score(scores,labels),ref['G09_silhouette_mean']);
with out.open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=checks[0]);w.writeheader();w.writerows(checks)
print(f'{sum(r["pass_check"] for r in checks)}/{len(checks)} independent checks passed')
