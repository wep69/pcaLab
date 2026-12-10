"""Independent NumPy/SciPy references; does not invoke R or pcaLab."""
from pathlib import Path
import sys,csv,json
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from scipy.linalg import subspace_angles
from scipy.stats import chi2

root=Path(sys.argv[1]); out=Path(sys.argv[2]); out.mkdir(parents=True,exist_ok=True)
reg=pd.read_csv(root/'inst/validation/editorial09BR01/dataset_registry.csv').set_index('dataset')
ref=root/'inst/validation/benchmark09A/reference'
def data(id):
    r=reg.loc[id]; d=pd.read_csv(root/'inst/validation/editorial09BR01/datasets'/r.file)
    return d,d[r.response_columns.split(';')].to_numpy(float),r.response_columns.split(';')
def pca(x,scale=True):
    z=x-x.mean(0)
    if scale: z=z/x.std(0,ddof=1)
    u,d,vt=np.linalg.svd(z,full_matrices=False); v=vt.T
    for j in range(v.shape[1]):
        if v[np.argmax(abs(v[:,j])),j]<0: v[:,j]*=-1
    return z,d*d/(len(z)-1),v,z@v
plt.rcParams.update({'font.size':10,'font.family':'DejaVu Sans','axes.spines.top':False,'axes.spines.right':False,'svg.fonttype':'none','figure.dpi':130,'axes.titleweight':'bold'})
blue='#0072B2'; orange='#D55E00'; green='#009E73'; grey='#7B8794'
inv=[]; nums=[]; checks={}
def metric(ch,key,v): nums.append({'chapter':ch,'metric':key,'value':float(v)})
def plot(ch,i,slug,caption,source,draw):
    fig,ax=plt.subplots(figsize=(7.4,4.3)); draw(ax); fig.tight_layout(); name=f'{ch:02d}-{i:02d}-{slug}.svg'; fig.savefig(out/name,bbox_inches='tight'); plt.close(fig)
    inv.append({'chapter':f'v{ch:02d}','file':name,'caption':caption,'source':source})
def line(ax,y,**kw): ax.plot(np.arange(1,len(y)+1),y,marker='o',color=blue,**kw); ax.set_xlabel('Component')
def heat(ax,m,xlab,ylab,lim=None):
    im=ax.imshow(m,aspect='auto',cmap='RdBu_r' if lim else 'viridis',vmin=-lim if lim else None,vmax=lim if lim else None); ax.set(xlabel=xlab,ylabel=ylab); ax.figure.colorbar(im,ax=ax,shrink=.84)
d1,x1,n1=data('G01'); d2,x2,n2=data('G02'); d7,x7,n7=data('G07'); d10,x10,n10=data('G10'); d11,x11,n11=data('G11'); d12,x12,n12=data('G12')
# v01: exact small centered matrix.
a=np.array([[-2.,-1.],[-1.,-2.],[1.,0.],[2.,3.]])
z,e,v,t=pca(a,False); k=1; rec=t[:,:1]@v[:,:1].T
for j,val in enumerate(e):metric(1,f'hand_eigen_{j+1}',val)
metric(1,'hand_rank1_sse',np.sum((z-rec)**2)); checks['hand_trace']=bool(np.isclose(e.sum(),np.trace(np.cov(a,rowvar=False))))
checks['hand_sse']=bool(np.isclose(np.sum((z-rec)**2),(len(z)-1)*e[1]))
def projection(ax):
    ax.scatter(*z.T,color=blue,label='Centered rows'); ax.scatter(*rec.T,facecolors='none',edgecolors=orange,label='PC1 projections');
    for p,q in zip(z,rec):ax.plot([p[0],q[0]],[p[1],q[1]],'--',color=grey,lw=1)
    l=np.linspace(-4,4,50)[:,None]*v[:,0]; ax.plot(*l.T,color=orange,label='PC1'); ax.set(xlabel='Centered trait 1',ylabel='Centered trait 2',title='Orthogonal projection on the first axis');ax.set_aspect('equal');ax.legend(fontsize=8)
plot(1,1,'projection','Orthogonal projections of four centered rows; dashed segments are reconstruction residuals.','Exact four-row teaching matrix',projection)
angles=np.linspace(0,180,361); dirs=np.c_[np.cos(np.deg2rad(angles)),np.sin(np.deg2rad(angles))]; ray=np.einsum('ij,jk,ik->i',dirs,np.cov(a,rowvar=False),dirs)
def rayleigh(ax):ax.plot(angles,ray,color=blue);ax.axhline(e[0],ls='--',color=orange,label='Largest eigenvalue');ax.set(xlabel='Direction (degrees)',ylabel='Sample projected variance',title='Rayleigh quotient over all unoriented axes');ax.legend()
plot(1,2,'rayleigh','The Rayleigh quotient reaches the largest eigenvalue at the leading axis.','Four-row teaching matrix',rayleigh)
z1,e1,v1,t1=pca(x1); z11,e11,v11,t11=pca(x11,False);z12,e12,v12,t12=pca(x12)
for j,val in enumerate(e1):metric(1,f'G01_eigen_{j+1}',val)
plot(1,3,'g01-spectrum','The four ordered eigenvalues of standardized synthetic crop traits.','G01, sample correlation PCA',lambda ax:(line(ax,e1),ax.set(ylabel='Eigenvalue',title='Correlation eigenspectrum of G01')))
def loss(ax):
    ranks=np.arange(len(e1)+1); sse=(len(z1)-1)*np.array([e1[i:].sum() for i in ranks]); ax.plot(ranks,sse,'o-',color=blue);ax.set(xlabel='Retained rank',ylabel='Squared Frobenius error',title='Reconstruction loss decreases with retained rank',xticks=ranks)
plot(1,4,'rank-loss','Exact truncated-SVD training loss for G01; not prediction error.','G01',loss)
# exact 3x3 near tie with off diagonal perturbation
pert=np.linspace(0,.12,61); ang=.5*np.arctan2(2*pert,.02)*180/np.pi
plot(1,5,'near-tie','An internal planar perturbation rotates PC1 while leaving the two-dimensional projector unchanged.','Exact matrix diag(1.6,1.58,0.4) plus symmetric off-diagonal perturbation',lambda ax:(ax.plot(pert,ang,color=blue,label='PC1 angle'),ax.plot(pert,np.zeros_like(pert),color=orange,ls='--',label='Plane angle'),ax.set(xlabel='Off-diagonal perturbation',ylabel='Angle (degrees)',title='Spectral proximity and axis rotation'),ax.legend()))
# v02
z7,e7,v7,t7=pca(x7); z7c,e7c,v7c,t7c=pca(x7,False)
for j,val in enumerate(e7):metric(2,f'G07_eigen_{j+1}',val)
checks['G07 trace']=bool(np.isclose(e7.sum(),x7.shape[1])); checks['G07 orthonormal']=bool(np.allclose(v7.T@v7,np.eye(len(e7))))
def scalecompare(ax):
    raw=x1.std(0,ddof=1); ax.bar(np.arange(4),raw,color=blue);ax.set_xticks(np.arange(4),['Yield','Height','Leaf N','Leaf P']);ax.set(ylabel='SD in each original unit',title='Different numerical scales in G01');ax.set_yscale('log')
plot(2,1,'trait-scales','Marginal standard deviations in original, heterogeneous units; not directly comparable physical magnitudes.','G01',scalecompare)
def spectra(ax):ax.plot(np.arange(1,6),100*e7c/e7c.sum(),'o-',color=orange,label='Covariance');ax.plot(np.arange(1,6),100*e7/e7.sum(),'o-',color=blue,label='Correlation');ax.set(xlabel='Component',ylabel='Variance share (%)',title='Scaling changes the target geometry');ax.legend()
plot(2,2,'scaling-spectrum','Different variance shares after covariance and correlation PCA on five nutrient concentrations.','G07',spectra)
def scores(ax):
    for label,sub in d1.groupby('trt'): ax.scatter(t1[sub.index,0],t1[sub.index,1],label=str(label),s=27)
    ax.axhline(0,lw=.7,color=grey);ax.axvline(0,lw=.7,color=grey);ax.set(xlabel='PC1 score',ylabel='PC2 score',title='Active scores and supplementary treatment labels');ax.legend(ncol=2,fontsize=8);ax.set_aspect('equal',adjustable='datalim')
plot(2,3,'scores','Treatment labels are overlaid after fitting standardized G01 traits.','G01',scores)
def circle(ax):
    r=v7[:,:2]*np.sqrt(e7[:2]);ax.add_patch(plt.Circle((0,0),1,fill=False,color=grey));
    for q,l in zip(r,['N','P','K','Ca','Mg']):ax.annotate('',xy=q,xytext=(0,0),arrowprops=dict(arrowstyle='->',color=blue));ax.text(q[0]*1.08,q[1]*1.08,l,fontsize=10,ha='center')
    ax.axhline(0,color=grey,lw=.6);ax.axvline(0,color=grey,lw=.6);ax.set(xlim=(-1.2,1.2),ylim=(-1.2,1.2),xlabel='Correlation with PC1',ylabel='Correlation with PC2',title='Correlation circle for nutrients');ax.set_aspect('equal')
plot(2,4,'circle','Correlations between active nutrient variables and scores, not unit eigenvectors.','G07',circle)
w=d2.weight.to_numpy();w=w/w.sum(); zz=(x2-x2.mean(0))/x2.std(0,ddof=1);zz=zz-w@zz; ew,vw=np.linalg.eigh(zz.T@(w[:,None]*zz));ew=ew[::-1]; z2,e2,v2,t2=pca(x2)
for j,val in enumerate(ew):metric(2,f'G02_weighted_eigen_{j+1}',val)
checks['weighted centered']=bool(np.allclose(w@zz,0));checks['weighted trace']=bool(np.isclose(ew.sum(),np.sum(w[:,None]*zz**2)))
def weighted(ax):ax.plot(np.arange(1,5),e2,'o-',color=blue,label='Unweighted, n−1');ax.plot(np.arange(1,5),ew,'s-',color=orange,label='Weighted, sum(w)=1');ax.set(xlabel='Component',ylabel='Eigenvalue',title='Two weighting and denominator conventions');ax.legend()
plot(2,5,'weighted-spectrum','Observation weights with unit variable weights; the scale is estimated before weighted recentering.','G02, illustrative weights',weighted)
# v03: parallel reference, masking and bootstrap angles.
rng=np.random.default_rng(9303); obs=e1; null=np.array([pca(np.column_stack([rng.permutation(x1[:,j]) for j in range(x1.shape[1])]))[1] for _ in range(499)]); up=np.quantile(null,.95,axis=0,method='median_unbiased'); mean=null.mean(0)
for j,val in enumerate(up):metric(3,f'G01_null95_PC{j+1}',val)
def pa(ax):ax.plot(np.arange(1,5),obs,'o-',color=blue,label='Observed');ax.plot(np.arange(1,5),mean,'o--',color=grey,label='Null mean');ax.plot(np.arange(1,5),up,'s--',color=orange,label='Null 95th percentile');ax.set(xlabel='Component',ylabel='Eigenvalue',title='Column-permutation reference spectrum');ax.legend()
plot(3,1,'parallel','499 independent column permutations, fixed seed; descriptive independent reference, not pca_test.','G01 synthetic rows; exchangeability only for illustration',pa)
def broken(ax):
    bs=np.array([sum(1/np.arange(j,5))/4 for j in range(1,5)]);ax.bar(np.arange(1,5)-.17,e1/e1.sum()*100,width=.34,color=blue,label='Observed');ax.bar(np.arange(1,5)+.17,bs*100,width=.34,color=orange,label='Broken stick');ax.set(xlabel='Component',ylabel='Share (%)',title='A descriptive random-partition baseline');ax.legend()
plot(3,2,'broken-stick','Broken-stick expectations versus observed variance shares; not a significance test.','G01',broken)
def maskfit(x,mask,k,iters=80):
    obs=x.copy();obs[mask]=np.nan;mu=np.nanmean(obs,axis=0);sd=np.nanstd(obs,axis=0,ddof=1);z=(obs-mu)/sd;fill=np.nan_to_num(z,nan=0.0)
    for _ in range(iters):
        u,d,v=np.linalg.svd(fill,full_matrices=False); r=(u[:,:k]*d[:k])@v[:k,:]; delta=np.linalg.norm(fill[mask]-r[mask]);fill[mask]=r[mask]
        if delta<1e-7:break
    return r*sd+mu,sd
# masking kept common across ranks and never uses held-out values to estimate means/sd.
cv=[]; rng=np.random.default_rng(9350)
for b in range(30):
    mask=np.zeros(x7.shape,bool); mask.flat[rng.choice(x7.size,round(.12*x7.size),replace=False)]=True
    if np.any(mask.all(0)) or np.any(mask.all(1)):continue
    cv.append([np.mean((((x7-maskfit(x7,mask,k)[0])/np.nanstd(np.where(mask,np.nan,x7),axis=0,ddof=1))[mask])**2) for k in range(1,5)])
cv=np.array(cv);np.savetxt(out/'masked_cv_G07.csv',cv,delimiter=',',header='rank1,rank2,rank3,rank4',comments='')
for k,val in enumerate(cv.mean(0)):metric(3,f'G07_masked_mse_rank{k+1}',val)
def cvfig(ax):ax.boxplot(cv,tick_labels=['1','2','3','4'],showmeans=True);ax.set(xlabel='Retained rank',ylabel='Held-out scaled MSE',title='Mask-first reconstruction validation')
plot(3,3,'masked-cv','Common random masks; preprocessing uses observed cells only. Thirty attempts; accepted masks have no fully absent row or column.','G07, independent iterative SVD baseline',cvfig)
clean=pd.read_csv(ref/'separated_cov_profiles.csv').iloc[:,:4].to_numpy();zc,ec,vc,tc=pca(clean,False)
rng=np.random.default_rng(9304); aa={}
for name,x,vr in [('Separated',clean,vc),('Near tie',x11,v11)]:
    arr=[]
    for b in range(250):
        _,_,vb,_=pca(x[rng.integers(len(x),size=len(x))],False)
        arr.append([np.rad2deg(np.arccos(np.clip(abs(vr[:,0]@vb[:,0]),0,1))),np.rad2deg(subspace_angles(vr[:,:2],vb[:,:2]).max())])
    aa[name]=np.array(arr)
    for j,lab in enumerate(['axis','plane']):metric(3,f'{name}_median_{lab}_angle_deg',np.median(aa[name][:,j]))
def angfig(ax):ax.boxplot([aa['Separated'][:,0],aa['Separated'][:,1],aa['Near tie'][:,0],aa['Near tie'][:,1]],tick_labels=['Separated\nPC1','Separated\nplane','Near tie\nPC1','Near tie\nplane'],showmeans=True);ax.set(ylabel='Angle (degrees)',title='Axis and plane bootstrap stability')
plot(3,4,'bootstrap-angles','250 iid row bootstrap samples per fixture. Axis sign is ignored; plane uses the largest principal angle.','09A separated covariance fixture and G11',angfig)
pilot=pd.read_csv(ref/'pilot_summary.csv')
def cover(ax):
    labs=[('Near tie' if r.scenario=='near_tie' else 'Separated')+'\n'+('PC1 contribution' if 'contribution' in r.metric else 'Communality') for r in pilot.itertuples()]; xx=np.arange(len(labs));ax.bar(xx-.17,pilot.conditional_coverage*100,.34,color=blue,label='Conditional');ax.bar(xx+.17,pilot.reported_and_covered*100,.34,color=orange,label='Emission & coverage');ax.axhline(95,ls='--',color=grey);ax.set_xticks(xx,labs,fontsize=8);ax.set(ylabel='Percentage',ylim=(0,105),title='Pilot coverage is not uniformly nominal');ax.legend(fontsize=8)
plot(3,5,'coverage','Previously executed 09A pilot: conditional coverage and joint emission/coverage have different denominators.','09A pilot_summary.csv',cover)
# v04 compare same fixed clean geometry; injection location from difference.
assert clean.shape==x10.shape
changed=np.where(np.max(abs(clean-x10),axis=1)>1e-8)[0]; checks['contamination fixture changed row']=len(changed)==1
z10=(x10-clean.mean(0)); zc=clean-clean.mean(0); vt=vc[:,:2]; s=z10@vt; r=z10-s@vt.T; sd=np.sqrt(np.sum(s*s/ec[:2],axis=1));od=np.linalg.norm(r,axis=1)
metric(4,'changed_row_1based',changed[0]+1);metric(4,'changed_row_score_distance',sd[changed[0]]);metric(4,'changed_row_orthogonal_distance',od[changed[0]])
def diag(ax):ax.scatter(sd,od,color=blue,s=24,alpha=.7);ax.scatter(sd[changed],od[changed],color=orange,s=65,marker='x',label='Injected row');ax.axvline(np.sqrt(chi2.ppf(.975,2)),ls='--',color=grey,label='Reference SD cutoff');ax.set(xlabel='Score distance',ylabel='Orthogonal distance',title='Diagnosis in a frozen clean rank-two fit');ax.legend(fontsize=8)
plot(4,1,'diagnostics','Projection into clean reference, preserving the injected row; dashed chi-square reference is heuristic.','G10 and its matched clean 09A fixture',diag)
_,ex,vx,tx=pca(x10,False)
ang=float(np.rad2deg(subspace_angles(vc[:,:2],vx[:,:2]).max()));metric(4,'clean_contaminated_plane_angle_deg',ang)
def spec(ax):ax.plot(np.arange(1,5),ec,'o-',color=blue,label='Clean');ax.plot(np.arange(1,5),ex,'s-',color=orange,label='Contaminated');ax.set(xlabel='Component',ylabel='Covariance eigenvalue',title='A single changed row alters the spectrum');ax.legend()
plot(4,2,'spectrum-contamination','Independent classical covariance PCA before and after injection; both fits use their own means.','G10 and matched clean fixture',spec)
plot(4,3,'residuals','Cellwise residuals from the frozen clean rank-two fit; signs and magnitude retained.','G10',lambda ax:(heat(ax,r,'Variable index','Row index',float(np.max(abs(r)))),ax.set_title('Residual matrix under the clean projection')))
# transparent thresholded loading proxy, not sparse PCA estimate.
vv=v7[:,0]; thresh=np.linspace(0,.7,71); nz=[];capture=[]
for h in thresh:
    a=np.sign(vv)*np.maximum(abs(vv)-h,0);norm=np.linalg.norm(a);nz.append(np.count_nonzero(a));capture.append(np.var(z7@(a/norm),ddof=1)/e7[0] if norm>0 else np.nan)
def sparse(ax):ax.plot(thresh,capture,color=blue,label='Relative projected variance');ax.set(xlabel='Soft-threshold value',ylabel='Relative variance',ylim=(0,1.05),title='An illustrative sparsity–variance trade-off');ax2=ax.twinx();ax2.step(thresh,nz,color=orange,where='mid');ax2.set_ylabel('Nonzero coefficients',color=orange);ax.legend(loc='lower left',fontsize=8)
plot(4,4,'threshold','Soft-thresholded and renormalized PC1 only; not a sparse PCA fit or a pcaLab output.','G07',sparse)
# known contamination matrix and leave-one-out angle
loo=[]
for i in range(len(x10)):
    _,_,vl,_=pca(np.delete(x10,i,axis=0),False);loo.append(np.rad2deg(subspace_angles(vx[:,:2],vl[:,:2]).max()))
def infl(ax):ax.scatter(np.arange(1,len(loo)+1),loo,color=blue,s=18);ax.scatter(changed+1,np.array(loo)[changed],color=orange,marker='x',s=70,label='Injected row');ax.set(xlabel='Omitted row (diagnostic only)',ylabel='Largest plane angle (degrees)',title='Leave-one-row influence on the fitted plane');ax.legend(fontsize=8)
plot(4,5,'influence','Deletion used only for sensitivity measurement; no row is removed from the dataset.','G10',infl)
# v05
rng=np.random.default_rng(9305); mask=np.zeros(x7.shape,bool);mask.flat[rng.choice(x7.size,45,replace=False)]=True; assert not mask.all(0).any() and not mask.all(1).any()
plot(5,1,'missing-pattern','Artificial random masking of 45 known cells; red indicates held-out, not natural missingness.','G07',lambda ax:(ax.imshow(mask,aspect='auto',cmap=matplotlib.colors.ListedColormap(['#E6EDF3',orange])),ax.set(xticks=np.arange(5),xticklabels=['N','P','K','Ca','Mg'],ylabel='Observation',title='Controlled missing-cell pattern')))
rec,sdmask=maskfit(x7,mask,2,200); err=((x7-rec)/sdmask)[mask]; metric(5,'G07_masked_rank2_rmse',np.sqrt(np.mean(err**2)))
def predicted(ax):
    for j,n in enumerate(['N','P','K','Ca','Mg']):
        sel=mask[:,j];mu=x7[~sel,j].mean();ax.scatter((x7[sel,j]-mu)/sdmask[j],(rec[sel,j]-mu)/sdmask[j],label=n,s=28)
    lo,hi=ax.get_xlim();lo2,hi2=ax.get_ylim();a=min(lo,lo2);b=max(hi,hi2);ax.plot([a,b],[a,b],'--',color=grey);ax.set(xlabel='Held-out truth (training-scaled)',ylabel='Prediction (training-scaled)',title='Reconstruction of artificially masked values');ax.legend(fontsize=8,ncol=2)
plot(5,2,'heldout','Only artificially masked known cells are scored; training-only means and scales.','G07 independent rank-two iterative SVD',predicted)
rank=np.linalg.matrix_rank(z12);metric(5,'G12_centered_rank',rank);checks['G12 rank ceiling']=bool(rank<=31);checks['G12 trace']=bool(np.isclose(e12.sum(),80))
def high(ax):
    vals=np.r_[e12,np.zeros(80-len(e12))];ax.plot(np.arange(1,81),vals,'o-',ms=2.3,color=blue);ax.axvline(31.5,ls='--',color=orange,label='Centered rank ceiling 31');ax.set(xlabel='Component',ylabel='Sample correlation eigenvalue',title='More variables than observations');ax.legend()
plot(5,3,'highdim-rank','G12 has n=32, p=80; the sample correlation matrix has at most 31 nonzero eigenvalues.','G12',high)
# isotropic shrinkage illustration, not corpcor implementation
S=z12.T@z12/(len(z12)-1); vals=np.linalg.eigvalsh(S)[::-1]; target=np.trace(S)/len(S); lam=.2; es=(1-lam)*vals+lam*target;metric(5,'G12_isotropic_shrink_min_eigen',es.min())
def shrink(ax):ax.plot(np.arange(1,81),vals,color=blue,label='Sample');ax.plot(np.arange(1,81),es,color=orange,label='20% identity shrinkage');ax.set(xlabel='Component',ylabel='Eigenvalue',title='Regularization changes covariance estimation');ax.legend()
plot(5,4,'shrinkage','Illustrative isotropic target; not corpcor output. Full covariance rank does not increase centered score rank.','G12',shrink)
# randomized independent range finder
rng=np.random.default_rng(9306);k=3; opt=np.sum(e12[k:])*(len(z12)-1); errors=[]
for overs in [0,2,5,10]:
    for power in [0,1,2]:
        for b in range(10):
            Y=z12@rng.normal(size=(z12.shape[1],k+overs));Q=np.linalg.qr(Y,mode='reduced')[0]
            for _ in range(power):Q=np.linalg.qr(z12@(z12.T@Q),mode='reduced')[0]
            _,_,vv=np.linalg.svd(Q.T@z12,full_matrices=False);V=vv[:k].T;ratio=np.linalg.norm(z12-z12@V@V.T,'fro')**2/opt;errors.append((overs,power,b,ratio))
errdf=pd.DataFrame(errors,columns=['oversample','power','replicate','loss_ratio']);errdf.to_csv(out/'randomized_loss_G12.csv',index=False)
checks['randomized loss lower bound']=bool((errdf.loss_ratio>=1-1e-10).all())
def rand(ax):
    for q,g in errdf.groupby('power'):
        s=g.groupby('oversample').loss_ratio.agg(['median','min','max']);ax.plot(s.index,s['median'],'o-',label=f'Power {q}');ax.fill_between(s.index.to_numpy(float),s['min'].to_numpy(float),s['max'].to_numpy(float),alpha=.15)
    ax.axhline(1,color=grey,ls='--');ax.set(xlabel='Oversampling directions',ylabel='Loss / optimal rank-three loss',title='Randomized approximation accuracy');ax.legend()
plot(5,5,'randomized','Ten independent random sketches per parameter combination; reorthogonalized range finder, not pcaLab timing.','G12',rand)
checks['all figures generated']=len(inv)==25
checks['all numeric finite']=all(np.isfinite(r['value']) for r in nums)
pd.DataFrame(inv).to_csv(out/'figure_inventory.csv',index=False);pd.DataFrame(nums).to_csv(out/'numeric_reference.csv',index=False)
(out/'numeric_checks.json').write_text(json.dumps(checks,indent=2));print(json.dumps(checks)); assert all(checks.values())
