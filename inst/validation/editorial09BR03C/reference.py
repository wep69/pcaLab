from pathlib import Path
import numpy as np, pandas as pd, sys
from scipy.linalg import subspace_angles
root=Path(sys.argv[1]); out=Path(sys.argv[2]); reg=pd.read_csv(root/'dataset_registry.csv').set_index('dataset')
def data(id):
 r=reg.loc[id]; return pd.read_csv(root/'datasets'/r.file)[r.response_columns.split(';')].to_numpy(float)
def pca(x,scale=True):
 z=x-x.mean(0); z=z/x.std(0,ddof=1) if scale else z
 u,d,v=np.linalg.svd(z,full_matrices=False);return z,d,v.T
rows=[]
def record(ch,key,val): rows.append(dict(chapter=ch,metric=key,value=float(val)))
z,d,v=pca(data('G01')); T=z@v; H=T[:,:2]@np.diag(1/d[:2]**2)@T[:,:2].T
for k,val in [('max_leverage',np.diag(H).max()),('sum_leverage',np.trace(H)),('row1_total',np.dot(z[0],z[0])),('row1_retained',np.dot(T[0,:2],T[0,:2])),('row1_residual',np.dot(T[0,2:],T[0,2:])),('dual_eigen_max_error',np.max(np.abs(np.linalg.eigvalsh(z@z.T/23)[-4:][::-1]-d**2/23)))]:record('v01',k,val)
z,d,v=pca(data('G07')); T=z@v; r=v*d/np.sqrt(len(z)-1); R=z.T@z/(len(z)-1); R2=r[:,:2]@r[:,:2].T
for k,val in [('N_P_full_correlation',R[0,1]),('N_P_plane_correlation',R2[0,1]),('N_P_omitted_correlation',R[0,1]-R2[0,1]),('N_communality',R2[0,0]),('P_communality',R2[1,1]),('largest_pair_error',np.max(np.abs((R-R2)[np.triu_indices(5,1)])))]:record('v02',k,val)
# Deliberate comparison of nulls: IID row permutations vs within-block permutations.
r=reg.loc['G02']; df=pd.read_csv(root/'datasets'/r.file); X=df[r.response_columns.split(';')].to_numpy(); groups=df.block.to_numpy(); z,d,v=pca(X); obs=d[0]**2/(len(z)-1);rng=np.random.default_rng(92103); a=[];b=[]
for _ in range(399):
 q=np.column_stack([rng.permutation(z[:,j]) for j in range(z.shape[1])]);a.append(np.linalg.svd(q,compute_uv=False)[0]**2/(len(z)-1));q=z.copy()
 for group in np.unique(groups):
  ix=np.where(groups==group)[0]
  for j in range(z.shape[1]): q[ix,j]=rng.permutation(z[ix,j])
 b.append(np.linalg.svd(q,compute_uv=False)[0]**2/(len(z)-1))
for k,val in [('observed_pc1',obs),('iid_q95',np.quantile(a,.95)),('block_q95',np.quantile(b,.95)),('iid_p',(1+np.sum(np.array(a)>=obs))/400),('block_p',(1+np.sum(np.array(b)>=obs))/400)]:record('v03',k,val)
x=data('G10');z,d,v=pca(x,False);loss=[]
for i in range(len(x)):
 q,dd,w=pca(np.delete(x,i,0),False);loss.append(np.rad2deg(subspace_angles(v[:,:2],w[:,:2])).max())
for k,val in [('max_delete_angle',max(loss)),('max_delete_row',np.argmax(loss)+1),('median_delete_angle',np.median(loss)),('min_delete_angle',min(loss))]:record('v04',k,val)
z,d,v=pca(data('G12'));S=z.T@z/(len(z)-1);ev=np.linalg.eigvalsh(S)[::-1];tau=np.trace(S)/len(S)
for a in (0.05,.2,.5):
 sh=(1-a)*S+a*tau*np.eye(len(S));w=np.linalg.eigvalsh(sh);record('v05',f'shrink_{a}_min',w[0]);record('v05',f'shrink_{a}_condition',w[-1]/w[0]);record('v05',f'shrink_{a}_trace',w.sum())
record('v05','sample_max',ev[0]);record('v05','sample_trace',ev.sum());record('v05','centered_rank',np.linalg.matrix_rank(z))
df=pd.DataFrame(rows);df.to_csv(out/'numeric_reference_R03C.csv',index=False);print(df.to_string(index=False))
# numerical invariants (not package execution)
assert abs(rows[1]['value']-2)<1e-10
assert abs(rows[2]['value']-rows[3]['value']-rows[4]['value'])<1e-10
assert rows[5]['value']<1e-10
assert abs(R[0,1]-R2[0,1])<=np.sqrt((1-R2[0,0])*(1-R2[1,1]))+1e-10
assert np.all(np.diff([df.loc[df.metric==f'shrink_{a}_condition','value'].iloc[0] for a in (.05,.2,.5)])<0)
