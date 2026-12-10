"""Independent numerical references. Never imports or executes pcaLab.
Run: python benchmark_reference.py OUTPUT_DIR
"""
import sys, csv, time, platform
from pathlib import Path
import numpy as np
import pandas as pd
from scipy.optimize import linear_sum_assignment
from scipy.cluster.hierarchy import linkage, cut_tree
from sklearn.cluster import KMeans, DBSCAN
from sklearn.mixture import GaussianMixture
from sklearn.metrics import adjusted_rand_score, silhouette_score
from threadpoolctl import threadpool_limits
out=Path(sys.argv[1]); out.mkdir(parents=True,exist_ok=True)
cols=['V1','V2','V3','V4']; rng=np.random.default_rng(20261203)
Q=np.array([[1,1,1,1],[1,-1,1,-1],[1,1,-1,-1],[1,-1,-1,1]])/2
spectra={'separated':np.array([2.4,.9,.5,.2]),'near_tie':np.array([1.6,1.58,.6,.22])}
def fit(X,scale):
    Z=X-X.mean(0)
    if scale: Z=Z/Z.std(0,ddof=1)
    _,s,vt=np.linalg.svd(Z,full_matrices=False); return Z,s*s/(len(Z)-1),vt.T
fixtures=[]; refs=[]; matrices=[]; checks=[]
def case(name,X,scale,source,level='plain',trt=None):
    Z,e,V=fit(X,scale); P=V[:,:2]@V[:,:2].T
    E,W=np.linalg.eigh(np.cov(Z,rowvar=False)); E=E[::-1]; W=W[:,::-1]; gap=(e[1]-e[2])/e[1]
    err=np.linalg.norm(P-W[:,:2]@W[:,:2].T) if gap>1e-8 else np.nan
    assert np.allclose(e,E,atol=1e-9,rtol=1e-9)
    if gap>1e-8: assert err<1e-7
    R=Z-Z@P; rec=np.sum(R**2)/np.sum(Z**2); assert abs(rec-(1-e[:2].sum()/e.sum()))<1e-10
    refs.append(dict(case=name,source=source,level=level,scale=int(scale),n=len(X),p=X.shape[1],e1=e[0],e2=e[1],e3=e[2],e4=e[3],pve2=e[:2].sum()/e.sum(),reconstruction_rel_sse=rec,gap2=gap,eigen_svd_error=np.max(np.abs(e-E)),projector_eigen_svd_error=err))
    for i in range(4):
        for j in range(4): matrices.append(dict(case=name,row=i+1,col=j+1,projector=P[i,j]))
    pd.DataFrame(X,columns=cols).assign(profile_id=(trt if trt is not None else [f'r{i+1:03}' for i in range(len(X))])).to_csv(out/f'{name}_profiles.csv',index=False)
    return e,P
# exact finite-sample covariance via centered QR, deliberately tied leading eigenvalues and distinct boundary.
A=rng.normal(size=(80,4)); U=np.linalg.qr(A-A.mean(0))[0]; X=U@np.diag(np.sqrt(79*spectra['separated']))@Q.T
Xnear=U@np.diag(np.sqrt(79*spectra['near_tie']))@Q.T
Xtie=U@np.diag(np.sqrt(79*np.array([1.6,1.6,.6,.2])))@Q.T
Xout=X.copy(); Xout[0,0]+=12; Xunits=X.copy(); Xunits[:,0]*=1000
Xcol=X.copy(); Xcol[:,3]=Xcol[:,0]+1e-5*Xcol[:,1]
for nm,x in [('separated',X),('near_tie',Xnear),('exact_tie',Xtie),('outlier',Xout),('mixed_units',Xunits),('collinear',Xcol)]:
    for sc in (True,False): case(f'{nm}_{"uv" if sc else "cov"}',x,sc,nm)
# Construct connected incomplete block layout (five missing cells, no hidden deletion).
trt=np.repeat(np.arange(5),6); block=np.tile(np.arange(6),5)
T=rng.normal(size=(5,4))*1.5; H=rng.normal(size=(6,4))*1.2
Y=10+T[trt]+H[block]+rng.normal(scale=.25,size=(30,4)); weight=1+(block+1)/6
full=pd.DataFrame(Y,columns=cols).assign(observation_id=[f'P{i+1:02}' for i in range(30)],trt=[f'T{i+1}' for i in trt],block=[f'B{i+1}' for i in block],weight=weight)
for nm,df in [('balanced',full),('unbalanced',full.loc[~((trt==block)&(trt<5))].copy())]:
    df.to_csv(out/f'{nm}_design.csv',index=False); xx=df[cols].to_numpy(); ti=np.array([int(x[1:])-1 for x in df.trt]); bi=np.array([int(x[1:])-1 for x in df.block]); w=df.weight.to_numpy()
    # full rank treatment + block model, baseline block omitted; average prediction across all six blocks.
    D=np.column_stack([np.eye(5)[ti],np.eye(6)[bi,1:]]); beta=np.linalg.lstsq(D,xx,rcond=None)[0]; assert np.linalg.matrix_rank(D)==10
    adjusted=beta[:5]+beta[5:].sum(0)/6
    means=np.vstack([xx[ti==i].mean(0) for i in range(5)]); weighted=np.vstack([np.average(xx[ti==i],axis=0,weights=w[ti==i]) for i in range(5)])
    for level,arr in [('individual',xx),('means',means),('weighted_means',weighted),('adjusted_means',adjusted)]:
        case(nm+'_'+level,arr,True,nm,level,df.observation_id.to_list() if level=='individual' else [f'T{i+1}' for i in range(5)])
    if nm=='balanced': assert np.allclose(means,adjusted)
    else: assert np.linalg.norm(means-adjusted)>0.1
pd.DataFrame(refs).to_csv(out/'oracle_geometry.csv',index=False); pd.DataFrame(matrices).to_csv(out/'oracle_projectors.csv',index=False)
# Clustering with known latent labels: no label order assumption, noise separate.
rows=[]; truth=np.repeat(np.arange(3),40)
for scenario,sep in [('well_separated',5.),('overlap',1.5)]:
    Xc=rng.normal(size=(120,4))*.75+np.array([[-sep,0,0,0],[0,sep,0,0],[sep,0,0,0]])[truth]
    Z,e,V=fit(Xc,True); S=Z@V[:,:2]; pd.DataFrame(Xc,columns=cols).assign(truth=truth+1).to_csv(out/f'cluster_{scenario}.csv',index=False)
    for method,lab in [('ward',cut_tree(linkage(S,method='ward'),n_clusters=3).ravel()),('kmeans',KMeans(n_clusters=3,n_init=25,random_state=123).fit_predict(S)),('gmm',GaussianMixture(n_components=3,n_init=5,random_state=123).fit_predict(S)),('dbscan',DBSCAN(eps=.5,min_samples=5).fit_predict(S))]:
        keep=lab>=0; n=keep.sum(); k=len(np.unique(lab[keep])); rows.append(dict(scenario=scenario,method=method,n=120,grouped=n,k=k,coverage=n/120,ari_grouped=adjusted_rand_score(truth[keep],lab[keep]) if n>1 else np.nan,silhouette=silhouette_score(S[keep],lab[keep]) if 1<k<n else np.nan))
pd.DataFrame(rows).to_csv(out/'oracle_clustering.csv',index=False)
# Monte Carlo pilot: population is correlation PCA, sample standardization re-estimated every draw.
# Match only retained two axes; flag adjacent full-spectrum gaps, including first omitted axis.
B=199; M=120; n=80; mrows=[]; samples=[]
def gaps(e):
    g=(e[:-1]-e[1:])/np.maximum(e[:-1],np.finfo(float).tiny);return np.minimum(np.r_[np.inf,g],np.r_[g,np.inf]),g
for scenario,e0 in spectra.items():
    C=Q@np.diag(np.sqrt(e0)); true=[100*Q[0,0]**2,np.sum(Q[0,:2]**2*e0[:2])]
    for rep in range(1,M+1):
        X=rng.normal(size=(n,4))@C.T; samples.append(pd.DataFrame(X,columns=cols).assign(scenario=scenario,replicate=rep)); Z,e,V=fit(X,True); local,bd=gaps(e); vals=[[],[]]; selected=[]
        for b in range(B):
            Zb,eb,Vb=fit(X[rng.integers(n,size=n)],True); gl,gb=gaps(eb); sim=np.abs(V[:,:2].T@Vb[:,:2]); ri,ci=linear_sum_assignment(-sim); j=ci[0]
            if local[0]>.05 and gl[j]>.05 and sim[0,j]>=.7:
                vals[0].append(100*Vb[0,j]**2); selected.append(abs(Vb[0,j])*np.sqrt(eb[j])>.70)
            if bd[1]>.05 and gb[1]>.05: vals[1].append(np.sum(Vb[0,:2]**2*eb[:2]))
        for h,metric in enumerate(['PC1_contribution_V1','PC1_PC2_communality_V1']):
            a=vals[h]; eligible=len(a); report=eligible>=100 and eligible/B>=.8; lo,hi=np.quantile(a,[.025,.975]) if report else (np.nan,np.nan)
            mrows.append(dict(scenario=scenario,replicate=rep,metric=metric,attempted=B,eligible=eligible,reported=int(report),covered=int(lo<=true[h]<=hi) if report else np.nan,lower=lo,upper=hi,truth=true[h],selection_frequency_070=np.mean(selected) if h==0 and selected else np.nan))
mc=pd.DataFrame(mrows);mc.to_csv(out/'pilot_replicates.csv',index=False);pd.concat(samples,ignore_index=True).to_csv(out/'pilot_samples.csv',index=False)
summary=[]
for (sc,met),g in mc.groupby(['scenario','metric']):
    r=int(g.reported.sum());c=int(g.covered.sum()); cov=c/r if r else np.nan
    summary.append(dict(scenario=sc,metric=met,replicates=len(g),reported=r,covered=c,report_rate=r/len(g),conditional_coverage=cov,coverage_mcse=np.sqrt(cov*(1-cov)/r) if r else np.nan,reported_and_covered=c/len(g),mean_eligible_fraction=(g.eligible/g.attempted).mean(),mean_selection_frequency_070=g.selection_frequency_070.mean()))
pd.DataFrame(summary).to_csv(out/'pilot_summary.csv',index=False)
(out/'python_environment.txt').write_text(f'{platform.platform()}\nPython {sys.version}\nNumPy {np.__version__}\n'+ '\n'.join(f'{x} {__import__(x).__version__}' for x in ['scipy','sklearn','pandas']))
print(pd.DataFrame(summary).to_string(index=False)); print(f'{len(refs)} geometric cases; {len(mc)} Monte Carlo metric-replicates; {2*M*B} bootstrap draws')
