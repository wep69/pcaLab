"""Independent reference calculations, not an execution of pcaLab. Requires NumPy and pandas."""
from pathlib import Path
import sys, json, csv
import numpy as np
import pandas as pd
root=Path(sys.argv[1]); out=Path(sys.argv[2]); out.mkdir(parents=True,exist_ok=True)
reg=pd.read_csv(root/'dataset_registry.csv').set_index('dataset')
def case(id):
 r=reg.loc[id]; d=pd.read_csv(root/'datasets'/r.file); return d,d[r.response_columns.split(';')].to_numpy(float)
def std(x): return (x-x.mean(0))/x.std(0,ddof=1)
def sqdist(a,b=None):
 if b is None:b=a
 return np.maximum((a*a).sum(1)[:,None]+(b*b).sum(1)[None,:]-2*a@b.T,0)
results=[]; checks={}
def metric(ch,case,name,value):results.append(dict(chapter=ch,case=case,metric=name,value=float(value)))
def check(name,condition):
 checks[name]=bool(condition)
 if not condition: raise AssertionError(name)
_,X=case('G07'); A=std(X[:60]); B=(X[60:]-X[:60].mean(0))/X[:60].std(0,ddof=1)
K=np.exp(-.3*sqdist(A)); Kn=np.exp(-.3*sqdist(B,A)); H=np.eye(len(A))-1/len(A); Kc=H@K@H
center=lambda a:a-a.mean(1)[:,None]-K.mean(0)[None,:]+K.mean()
v,U=np.linalg.eigh(Kc); alpha=U[:,-2:]/np.sqrt(v[-2:]); T=center(Kn)@alpha
err=np.max(np.abs(center(K)-Kc)); metric(6,'G07','kernel_centering_max_abs_error',err); check('training kernel centering',err<1e-10)
err=np.max(np.abs(center(Kn[:1])@alpha-T[:1])); metric(6,'G07','single_batch_projection_max_abs_error',err); check('new row batch invariance',err<1e-10)
Z=np.array([[0.,2.,8.],[.1,2.,8.]])
for delta in [.01,.1,.5]:
 L=np.log(Z+delta); clr=L-L.mean(1)[:,None]; metric(6,'zero illustration',f'clr_distance_delta_{delta}',np.linalg.norm(clr[0]-clr[1]));metric(6,'zero illustration',f'first_ratio_delta_{delta}',np.log((Z[0,0]+delta)/(Z[0,1]+delta)))
d,X4=case('G04'); a=pd.get_dummies(d.N_level,dtype=float).to_numpy(); b=pd.get_dummies(d.water,dtype=float).to_numpy(); D=(a[:,:,None]*b[:,None,:]).reshape(len(d),-1);keep=~((a[:,0]==1)&(b[:,0]==1)); Da=np.column_stack([np.ones(len(d)),a[:,1:],b[:,1:]])
for name,M in [('full',D),('missing_cell',D[keep]),('additive_missing_cell',Da[keep])]:metric(7,'G04',name+'_rank',np.linalg.matrix_rank(M))
check('full factorial rank',np.linalg.matrix_rank(D)==6); check('missing cell rank',np.linalg.matrix_rank(D[keep])==5);check('additive rank',np.linalg.matrix_rank(Da[keep])==4)
A=std(X[:,:3]); B=std(X[:,3:]); G=lambda a:a@a.T/(a*a).sum(); err=np.max(np.abs(G(A)-G(np.column_stack([A,A])))); metric(7,'G07','whole_block_duplication_error',err);check('whole-block duplication invariance',err<1e-10)
err=np.max(np.abs(G(A)-G(np.column_stack([A,A[:,0]]))));metric(7,'G07','one_column_duplication_change',err);check('single-column duplication changes metric',err>1e-6)
Z=std(X); U,s,V=np.linalg.svd(Z,full_matrices=False); T=U*s; ij=np.triu_indices(len(Z),1);full=sqdist(T)[ij];shown=sqdist(T[:,:2])[ij]; mask=full>1e-12; f=shown[mask]/full[mask]
for name,val in zip(['min','q25','median','q75','max'],np.quantile(f,[0,.25,.5,.75,1])):metric(8,'G07','pair_retained_fraction_'+name,val)
ratio=shown.sum()/full.sum(); metric(8,'G07','distance_weighted_fraction',ratio);check('distance weighted fraction equals PVE',abs(ratio-(s[:2]**2).sum()/(s**2).sum())<1e-10); check('pair fractions bounded',np.all((f>=-1e-10)&(f<=1+1e-10)))
d,X6=case('G06'); plots=d['plot'].unique(); test=d['plot'].isin(plots[:3]); metric(9,'G06','heldout_plots',len(set(d.loc[test,'plot'])));metric(9,'G06','heldout_rows',test.sum());check('plot split disjoint',not set(d.loc[test,'plot'])&set(d.loc[~test,'plot']))
E,V=np.linalg.eigh(np.cov(Z,rowvar=False));V=V[:,-2:];E=E[-2:]; C=100*V**2;R=np.corrcoef(Z.T,(Z@V).T)[:Z.shape[1],Z.shape[1]:];err=np.max(np.abs(R-V*np.sqrt(E))); metric(10,'G07','correlation_identity_error',err); check('correlation identity',err<1e-10);check('contributions sum 100',np.max(abs(C.sum(0)-100))<1e-10)
_,X9=case('G09');U,s,V=np.linalg.svd(std(X9),full_matrices=False); T=U[:,:3]*s[:3]; W=T/(s[:3]/np.sqrt(len(T)-1));err=np.max(abs(np.cov(W,rowvar=False)-np.eye(3)));metric(11,'G09','whitened_covariance_error',err);check('whitening covariance',err<1e-10);metric(11,'G09','distance_correlation',np.corrcoef(np.sqrt(sqdist(T)[np.triu_indices(len(T),1)]),np.sqrt(sqdist(W)[np.triu_indices(len(T),1)]))[0,1]);A=T[:12,:2];B=T[12:32,:2];ss=lambda a:((a-a.mean(0))**2).sum(); actual=ss(np.vstack([A,B]))-ss(A)-ss(B); expected=len(A)*len(B)/(len(A)+len(B))*((A.mean(0)-B.mean(0))**2).sum();metric(11,'G09','ward_merge_ss_increase',actual);metric(11,'G09','ward_identity_abs_error',abs(actual-expected));check('Ward merge identity',abs(actual-expected)<1e-10)
with (out/'numeric_reference_R04C.csv').open('w',newline='') as f:
 w=csv.DictWriter(f,fieldnames=list(results[0]));w.writeheader();w.writerows(results)
(out/'numeric_checks.json').write_text(json.dumps(checks,indent=2));print('metrics',len(results),'checks',len(checks))
