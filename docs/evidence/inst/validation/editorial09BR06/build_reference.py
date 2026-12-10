"""Independent R06 references. Usage: python build_reference.py <package root> <output dir>.
Does not run R or reproduce its RNG; examples are synthetic and not calibration studies.
"""
from pathlib import Path
import sys, numpy as np, pandas as pd, json, csv
from scipy.stats import rankdata, spearmanr
from scipy.cluster.hierarchy import linkage, fcluster, dendrogram
from scipy.spatial.distance import squareform
from scipy.linalg import subspace_angles
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
P=Path(sys.argv[1]); O=Path(sys.argv[2]); F=O/'figuresR06'; F.mkdir(parents=True,exist_ok=True)
D=P/'inst/validation/editorial09BR01'; reg=pd.read_csv(D/'dataset_registry.csv').set_index('dataset'); rng=np.random.default_rng(90613)
plt.rcParams.update({'font.size':10,'axes.spines.top':False,'axes.spines.right':False,'svg.fonttype':'none','figure.dpi':120})
refs=[]; figs=[]; checks={}; tables={}
def metric(ch,key,val,desc): refs.append(dict(chapter=ch,metric=key,value=float(val),definition=desc)); return val
def ck(name,ok): checks[name]=bool(ok); assert ok,name
def data(id):
 d=pd.read_csv(D/'datasets'/f'{id}.csv'); names=reg.loc[id,'response_columns'].split(';'); return d,names,d[names].to_numpy()
def fit(X,uv=True):
 Z=X-X.mean(0); s=Z.std(0,ddof=1); Z=Z/s if uv else Z; U,d,Vt=np.linalg.svd(Z,full_matrices=False); e=d*d/(len(X)-1); V=Vt.T; T=Z@V; return Z,e,V,T

def save(ch,i,title,caption):
 fig=plt.gcf(); fig.suptitle(title,fontsize=13,fontweight='bold');fig.tight_layout(rect=[0,0,1,.94]); name=f'v{ch}_{i:02}.svg';fig.savefig(F/name,bbox_inches='tight');plt.close(fig);figs.append(dict(chapter=ch,file=name,title=title,caption=caption))
def mdtable(key,frame):
 def fmt(x): return f'{x:.5f}' if isinstance(x,(float,np.floating)) else str(x)
 cols=list(frame.columns); tables[key]='| '+' | '.join(cols)+' |\n| '+' | '.join(['---']*len(cols))+' |\n'+'\n'.join('| '+' | '.join(fmt(x) for x in row)+' |' for row in frame.itertuples(index=False,name=None))
def bstick(p): return np.array([sum(1/np.arange(j,p+1))/p for j in range(1,p+1)])
def pa(X,B=399,normal=False):
 Z,e,V,T=fit(X); r=min(len(X)-1,X.shape[1]); out=[]
 for b in range(B):
  A=rng.normal(size=Z.shape) if normal else np.column_stack([rng.permutation(z) for z in Z.T]); A-=A.mean(0);out.append(np.linalg.svd(A,compute_uv=False)[:r]**2/(len(A)-1))
 return e[:r],np.array(out)
def seqpass(p): return int(np.argmax(~p)) if not np.all(p) else len(p)
def heat(M,x,y,label,vmin=None,vmax=None,cmap='viridis'):
 plt.figure(figsize=(7.6,4.6)); ax=plt.gca(); im=ax.imshow(M,aspect='auto',vmin=vmin,vmax=vmax,cmap=cmap);ax.set_xticks(range(len(x)),x,rotation=35,ha='right');ax.set_yticks(range(len(y)),y);plt.colorbar(im,ax=ax,label=label)
d7,n7,X7=data('G07'); d8,n8,X8=data('G08');d2,n2,X2=data('G02');d12,n12,X12=data('G12'); d11,n11,X11=data('G11');d9,n9,X9=data('G09')
Z,e,V,T=fit(X7); p=len(n7); comps=np.arange(1,p+1)
# 18: spectral references and leakage-aware cell reconstruction.
obs,null=pa(X7); _,normal=pa(X7,normal=True); q=np.quantile(null,.95,axis=0,method='median_unbiased'); qn=np.quantile(normal,.95,axis=0,method='median_unbiased')
plt.figure(figsize=(7.5,4.2));plt.plot(comps,obs,'o-',label='Observed');plt.plot(comps,q,'s--',label='Permutation 95%');plt.plot(comps,qn,'^--',label='Gaussian 95%');plt.axhline(1,color='gray',ls=':');plt.xticks(comps);plt.xlabel('Ordered component');plt.ylabel('Eigenvalue');plt.legend();save(18,1,'G07: distinct ordered-root references','399 independent references of each type; quantile type 8 equivalent. No R RNG equivalence.')
rows=[]
for id,X in [('G07',X7),('G08',X8),('G12',X12)]:
 zz,ee,vv,tt=fit(X);r=min(len(X)-1,X.shape[1]);ee=ee[:r];pve=ee/ee.sum();bs=bstick(r); edge=(1+np.sqrt(X.shape[1]/(len(X)-1)))**2; idx=np.flatnonzero(pve>bs)
 rows.append(dict(dataset=id,rank=r,**{'80%':np.searchsorted(np.cumsum(pve),.8)+1,'90%':np.searchsorted(np.cumsum(pve),.9)+1,'Kaiser':sum(ee>1),'broken stick':idx[-1]+1 if len(idx) else 0,'MP edge':sum(ee>edge)}))
mdtable('criteria',pd.DataFrame(rows)); metric(18,'G07_parallel_permutation',seqpass(obs>q),'consecutive leading roots above permutation 95th percentile');metric(18,'G07_parallel_normal',seqpass(obs>qn),'consecutive leading roots above Gaussian reference');
plt.figure(figsize=(7.8,4.5)); x=np.arange(3);cols=['80%','90%','Kaiser','broken stick','MP edge'];
for j,c in enumerate(cols):plt.bar(x+(j-2)*.15,[r[c] for r in rows],.15,label=c)
plt.xticks(x,[r['dataset'] for r in rows]);plt.ylabel('Suggested retained count');plt.legend(ncol=2);save(18,2,'Rank recommendations are not interchangeable','Deterministic criteria; broken-stick uses available rank as in current implementation.')
# same masks; training-only mean/scale versus full matrix preprocessing
errs=[]
for b in range(30):
 mask=np.zeros(X7.shape,bool);mask.flat[rng.choice(mask.size,int(.1*mask.size),replace=False)]=True
 if np.any(mask.all(0)) or np.any(mask.all(1)):continue
 train=np.where(mask,np.nan,X7); m=np.nanmean(train,0); s=np.nanstd(train,0,ddof=1)
 for mode,mu,sd in [('training cells',m,s),('full matrix',X7.mean(0),X7.std(0,ddof=1))]:
  target=(X7-mu)/sd; seen=np.where(mask,np.nan,target); init=np.nanmean(seen,0); A=np.where(mask,init,seen)
  for k in range(1,5):
   Y=A.copy()
   for it in range(200):
    u,ss,vt=np.linalg.svd(Y,full_matrices=False);rec=(u[:,:k]*ss[:k])@vt[:k];delta=np.sqrt(np.mean((Y[mask]-rec[mask])**2));Y[mask]=rec[mask]
    if delta<1e-6:break
   # Common evaluation scale: training-cell SD, to avoid target-dependent units
   err=np.mean(((rec[mask]*np.broadcast_to(sd,X7.shape)[mask]+np.broadcast_to(mu,X7.shape)[mask]-X7[mask])/np.broadcast_to(s,X7.shape)[mask])**2)
   errs.append([b,mode,k,err])
cv=pd.DataFrame(errs,columns=['repeat','preprocessing','rank','mse']);cv.to_csv(O/'masked_cv.csv',index=False); cvsum=cv.groupby(['preprocessing','rank']).mse.agg(['mean','std','count']).reset_index();cvsum['se']=cvsum['std']/np.sqrt(cvsum['count']);mdtable('cv',cvsum[['preprocessing','rank','mean','se','count']]);
plt.figure(figsize=(7.4,4.2));
for mode,z in cvsum.groupby('preprocessing'):plt.errorbar(z['rank'],z['mean'],yerr=z['se'],marker='o',label=mode)
plt.xlabel('Candidate rank');plt.ylabel('Masked MSE (training-scale units)');plt.xticks(range(1,5));plt.legend();save(18,3,'G07: masking and preprocessing','Same masks, comparison in common training-cell scale. Error bars are descriptive SE across masks; convergence rule differs from R.')
# held-out complete rows vs unseen target from other traits; frozen training geometry
perm=rng.permutation(len(X7)); tr=X7[perm[:50]];te=X7[perm[50:]];mu=tr.mean(0);sd=tr.std(0,ddof=1);ztr,ee,vv,tt=fit(tr);zte=(te-mu)/sd; recs=[]
for k in range(1,5):
 W=vv[:,:k]; full=np.mean((zte-zte@W@W.T)**2); A=W[:-1]; score=zte[:,:-1]@np.linalg.pinv(A.T);pred=score@W[-1]; partial=np.mean((zte[:,-1]-pred)**2);recs.append([k,full,partial])
mdtable('rowcv',pd.DataFrame(recs,columns=['rank','complete-row MSE','Mg held-out MSE']));plt.figure(figsize=(7.2,4.3));plt.plot([r[0] for r in recs],[r[1] for r in recs],'o-',label='All coordinates used');plt.plot([r[0] for r in recs],[r[2] for r in recs],'s--',label='Mg withheld');plt.xticks(range(1,5));plt.xlabel('Rank');plt.ylabel('Test error (standardized)');plt.legend();save(18,4,'Different reconstruction questions','Frozen fit on 50 training rows, 22 evaluation rows. Mg is withheld in partial projection.')
zz,ee,vv,tt=fit(X12);er=ee[:31];edge=(1+np.sqrt(80/31))**2;plt.figure(figsize=(7.3,4.2));plt.plot(np.arange(1,81),np.r_[er,np.zeros(49)],'.-',label='Spectrum with structural zeros');plt.axhline(edge,ls='--',label='MP screening edge');plt.axhline(1,ls=':',color='gray',label='Kaiser reference');plt.xlabel('Eigenvalue index');plt.ylabel('Eigenvalue');plt.legend();save(18,5,'G12: high-dimensional rank ceiling','32 rows, 80 variables; 31 nonzero directions and 49 structural zeros. MP edge is heuristic.');metric(18,'G12_MP_edge',edge,'(1+sqrt(80/31))^2');ck('G12 rank ceiling',np.linalg.matrix_rank(zz)==31);ck('full row projection monotonic',np.all(np.diff([r[1] for r in recs])<=1e-12));ck('broken stick normalization',abs(bstick(31).sum()-1)<1e-12)
# 19 exact independent columnwise null; p<n so full spectral Psi identity
B=999; E=[]; I=[]; C=[]
for b in range(B):
 A=np.column_stack([rng.permutation(x) for x in X7.T]);_,eb,vb,_=fit(A);E.append(eb);I.append(vb**2*eb**2);C.append(abs(vb*np.sqrt(eb)))
E=np.array(E);I=np.array(I);C=np.array(C);psi=np.sum((e-1)**2); psin=np.sum((E-1)**2,axis=1);phi=np.sqrt(psi/(p*(p-1)));pval=lambda obs,sim:(1+(sim>=obs).sum(axis=0))/(len(sim)+1)
axis_p=pval(e,E); pi=pval(V**2*e**2,I);pc=pval(abs(V*np.sqrt(e)),C)
def bh(pv):
 order=np.argsort(pv);z=np.minimum.accumulate((pv[order]*len(pv)/np.arange(1,len(pv)+1))[::-1])[::-1];out=np.empty_like(pv);out[order]=np.minimum(1,z);return out
qi=np.column_stack([bh(pi[:,j]) for j in range(p)]);qc=np.column_stack([bh(pc[:,j]) for j in range(p)])
metric(19,'G07_Psi',psi,'full spectrum squared departure from 1');metric(19,'G07_Phi',phi,'RMS off-diagonal correlation');metric(19,'G07_Psi_p',pval(psi,psin),'999 column permutations; corrected upper tail');mdtable('perm_axes',pd.DataFrame({'PC':comps,'root':e,'p':axis_p}));mdtable('perm_q',pd.DataFrame({'trait':n7,'PC1 index q':qi[:,0],'PC1 correlation q':qc[:,0],'PC2 index q':qi[:,1],'PC2 correlation q':qc[:,1]}));
plt.figure(figsize=(7.2,4.3));plt.hist(psin,bins=25,alpha=.8,label='Independent column permutations');plt.axvline(psi,color='tab:orange',lw=2,label='Observed');plt.xlabel('Psi statistic');plt.ylabel('Null count');plt.legend();save(19,1,'G07: global permutation reference','999 null matrices with preserved marginals; no experimental treatment test.')
plt.figure(figsize=(7.2,4.2));plt.boxplot(E,positions=comps,showfliers=False);plt.plot(comps,e,'o-',label='Observed');plt.xlabel('Ordered root');plt.ylabel('Eigenvalue');plt.legend();save(19,2,'G07: rank-of-roots null','Boxplots show the distribution of each ordered root, not simultaneous confidence bands.')
heat(qc,[f'PC{j}' for j in comps],n7,'BH-adjusted correlation p',0,1,'viridis_r');save(19,3,'G07: variable-by-axis inference','BH within each component, separately for the correlation family.')
# block restricted independent column permutations preserve column-specific block totals
zz,ee,vv,tt=fit(X2); blocks=d2.block.to_numpy();un=[];re=[]
for b in range(399):
 un.append(fit(np.column_stack([rng.permutation(x) for x in X2.T]))[1][0]);A=X2.copy()
 for g in np.unique(blocks):
  ii=np.flatnonzero(blocks==g)
  for j in range(A.shape[1]):A[ii,j]=rng.permutation(A[ii,j])
 re.append(fit(A)[1][0])
plt.figure(figsize=(7.3,4.3));plt.hist(un,bins=20,alpha=.55,label='Unrestricted');plt.hist(re,bins=20,alpha=.55,label='Within block');plt.axvline(ee[0],color='black',lw=2,label='Observed');plt.xlabel('Leading root');plt.ylabel('Null count');plt.legend();save(19,4,'G02: exchangeability changes the reference','Two illustrative column-permutation references, neither a calibrated treatment test.');metric(19,'G02_unrestricted_q95',np.quantile(un,.95),'first root');metric(19,'G02_restricted_q95',np.quantile(re,.95),'first root');
bs=np.array([19,99,199,399,999,4999]);plt.figure(figsize=(7.2,4.2));plt.loglog(bs,1/(bs+1),'o-');plt.axhline(.05,ls='--',color='gray');plt.xlabel('Permutation count B');plt.ylabel('Minimum attainable corrected p');save(19,5,'Monte Carlo resolution','Minimum is 1/(B+1), not zero.');ck('Psi correlation identity',abs(psi-np.sum((np.corrcoef(X7,rowvar=False)-np.eye(p))**2))<1e-10);ck('BH monotone versus raw',np.all(qi>=pi-1e-12) and np.all(qc>=pc-1e-12));ck('positive Monte Carlo p',np.all(axis_p>0))
# 20 metric geometry
c=100*V**2;r=V*np.sqrt(e);h=(r[:,:2]**2).sum(1);capt=(V[:,:2]**2*e[:2]).sum(1);sub=100*capt/e[:2].sum();mean=c[:,:2].mean(1)
mdtable('metrics',pd.DataFrame({'trait':n7,'v1':V[:,0],'corr1':r[:,0],'PC1 %':c[:,0],'h2':h,'subspace %':sub,'mean axis %':mean}));
plt.figure(figsize=(7.7,4.5));x=np.arange(p);plt.bar(x-.18,c[:,0],.36,label='Contribution (%)');plt.bar(x+.18,100*r[:,0]**2,.36,label='Squared correlation × 100');plt.xticks(x,n7,rotation=30,ha='right');plt.ylabel('Percentage (different denominators)');plt.legend();save(20,1,'G07: contribution and representation','Unit eigenvector contributions sum to 100; squared correlations describe each variable.')
zc,ec,vc,tc=fit(X7,False);sc=zc.std(0,ddof=1);rc=vc*np.sqrt(ec)/sc[:,None];subc=100*(vc[:,:2]**2*ec[:2]).sum(1)/ec[:2].sum();hc=(rc[:,:2]**2).sum(1)
plt.figure(figsize=(7.6,4.5));plt.bar(x-.18,sub,.36,label='Correlation PCA');plt.bar(x+.18,subc,.36,label='Covariance PCA');plt.xticks(x,n7,rotation=30,ha='right');plt.ylabel('Captured variance share (%)');plt.legend();save(20,2,'G07: metric choice changes variance shares','Covariance shares depend on original units; correlation shares weight standardized traits.');
plt.figure(figsize=(7.5,4.4));plt.bar(x-.18,h,.36,label='Communality');plt.bar(x+.18,hc,.36,label='Covariance PCA communality');plt.xticks(x,n7,rotation=30,ha='right');plt.ylabel('Fraction of own variance');plt.legend();save(20,3,'G07: representation quality by trait','Sum of squared score correlations on PCs 1 and 2, not a fraction of total matrix variance.');
R=np.corrcoef(X7,rowvar=False);om=R-r[:,:2]@r[:,:2].T;heat(om,n7,n7,'Omitted correlation',-1,1,'coolwarm');save(20,4,'G07: residual correlation after two PCs','Diagonal is unrepresented variance; off-diagonal is omitted correlation.');
theta=np.linspace(0,np.pi/2,181); contributions=np.array([100*(np.cos(t)*V[:,0]+np.sin(t)*V[:,1])**2 for t in theta]);plt.figure(figsize=(7.4,4.3));
for j,name in enumerate(n7):plt.plot(theta*180/np.pi,contributions[:,j],label=name)
plt.xlabel('Rotation within fixed plane (degrees)');plt.ylabel('First rotated direction contribution (%)');plt.legend(ncol=2);save(20,5,'Axis contributions depend on the basis','Rotations are illustrative; for unequal roots these are not alternative eigenvectors. Plane projector stays fixed.');metric(20,'G07_top2_inertia',e[:2].sum()/e.sum(),'selected fraction of total variance');metric(20,'G07_max_omitted_offdiag',np.max(abs(om[np.triu_indices(p,1)])),'maximum pairwise omitted correlation');ck('axis contributions sum',np.allclose(c.sum(0),100));ck('standardized communality proportional',np.allclose(sub,100*h/e[:2].sum()));ck('covariance correlation identity',np.allclose(rc,np.corrcoef(zc.T,tc.T)[:p,p:]));ck('omitted correlation Cauchy',np.all(abs(om)<=np.sqrt(np.maximum(0,1-h)[:,None]*np.maximum(0,1-h)[None,:])+1e-12))
# 21 OC exact fixed-fit grid
cut=np.linspace(.5,.7,21);crit=abs(r[:,:2]);sel=crit[:,:,None]>cut;pers=np.clip((crit.max(1)-.5)/.2,0,1);mdtable('oc',pd.DataFrame({'trait':n7,'critical PC1':crit[:,0],'critical PC2':crit[:,1],'any at .50':sel[:,:,0].any(1),'any at .70':sel[:,:,-1].any(1),'interval fraction':pers}));
plt.figure(figsize=(7.5,4.3));
for j in range(2):plt.plot(cut,cut/np.sqrt(e[j]),label=f'PC{j+1}');plt.xlabel('Correlation cutoff c');plt.ylabel('Absolute eigenvector threshold');plt.legend()
save(21,1,'Ovalles–Collins threshold by root','G07 fixed correlation PCA; original c=0.50 and sensitivity extension through 0.70.');
heat(sel.reshape(p*2,len(cut)).astype(float),[f'{t:.2f}' if i%2==0 else '' for i,t in enumerate(cut)],[f'{n} PC{j+1}' for n in n7 for j in range(2)],'Selected (1=yes)',0,1,'Blues');save(21,2,'G07: strict selection over the cutoff interval','Each row is one variable-axis pair; cutoff changes do not refit the PCA.');
plt.figure(figsize=(7.2,4.2));plt.bar(x,pers);plt.xticks(x,n7,rotation=30,ha='right');plt.ylim(0,1.08);plt.ylabel('Continuous interval fraction');save(21,3,'G07: variable-level persistence','Length fraction for selection on at least one of the two axes, not probability.');
plt.figure(figsize=(7.2,4.2));plt.step(cut,sel.sum((0,1)),where='post',label='Variable-axis pairs');plt.step(cut,sel.any(1).sum(0),where='post',label='Unique variables');plt.step(cut,sel.all(1).sum(0),where='post',label='Variables on both axes');plt.xlabel('Cutoff');plt.ylabel('Count');plt.legend();save(21,4,'G07: selection counts have different denominators','The unique-variable union must not be confused with the number of selected pairs.');
M=d2.groupby('trt')[n2].mean().to_numpy();_,ei,vi,ti=fit(X2);_,em,vm,tm=fit(M);ci=abs(vi[:,:2]*np.sqrt(ei[:2]));cm=abs(vm[:,:2]*np.sqrt(em[:2]));plt.figure(figsize=(7.3,4.2));x2=np.arange(4);plt.bar(x2-.18,ci.max(1),.36,label='Individual');plt.bar(x2+.18,cm.max(1),.36,label='Treatment means');plt.axhline(.5,ls='--',color='gray');plt.axhline(.7,ls=':',color='gray');plt.xticks(x2,n2);plt.ylabel('Maximum absolute correlation, PCs 1–2');plt.legend();save(21,5,'G02: selection depends on the experimental level','Same source, different standardized matrices and estimands; no inference.');metric(21,'G07_selected_pairs_050',sel[:,:,0].sum(),'strict pair count');metric(21,'G07_selected_pairs_070',sel[:,:,-1].sum(),'strict pair count');metric(21,'G07_selected_variables_070',sel[:,:,-1].any(1).sum(),'strict union count');ck('OC strict equivalent',np.array_equal(sel,(abs(V[:,:2])[:,:,None] > cut[None,None,:]/np.sqrt(e[:2])[None,:,None])));ck('OC nested selection',not np.any(sel[:,:,1:] & ~sel[:,:,:-1]));ck('OC per axis bound',all(np.sum(sel[:,j,0])<e[j]/.5**2+1e-12 for j in range(2)))
# 22 rank and redundancy
z8,e8,v8,t8=fit(X8);r8=abs(v8[:,:2]*np.sqrt(e8[:2]));w8=(v8[:,:2]**2*e8[:2]).sum(1);m8=(v8[:,:2]**2).mean(1);p8=np.clip((r8.max(1)-.5)/.2,0,1);rk=lambda x:rankdata(-x,method='average');cr8=rk(w8);pr8=rk(p8);co8=rankdata((cr8+pr8)/2);mdtable('rank8',pd.DataFrame({'trait':n8,'weighted rank':cr8,'mean-axis rank':rk(m8),'persistence rank':pr8,'consensus rank':co8}));
plt.figure(figsize=(7.6,4.5));x=np.arange(5);plt.plot(x,cr8,'o-',label='Weighted contribution');plt.plot(x,rk(m8),'s--',label='Mean axis contribution');plt.plot(x,pr8,'^--',label='Persistence');plt.plot(x,co8,'d-',label='Consensus');plt.xticks(x,n8,rotation=25,ha='right');plt.gca().invert_yaxis();plt.ylabel('Rank (1 = best)');plt.legend(ncol=2);save(22,1,'G08: different rank targets','The consensus uses weighted contribution and persistence, not mean-axis rank.');
C8=np.corrcoef(X8,rowvar=False);heat(C8,n8,n8,'Signed Pearson correlation',-1,1,'coolwarm');save(22,2,'G08: redundancy screening input','Absolute correlations define the linkage distance, but preserve the signed matrix for interpretation.');
chain=np.array([[1,.8,.3],[.8,1,.8],[.3,.8,1.]]) # PSD? determinant .014? 1+ .384-1.37=.014
L=linkage(squareform(1-chain,checks=False),method='complete');plt.figure(figsize=(6.7,4.3));dendrogram(L,labels=['A','B','C']);plt.axhline(.25,ls='--',color='gray',label='Cut: |r| ≥ .75');plt.ylabel('Complete-linkage height');plt.legend();save(22,3,'A high-correlation chain is not a clique','Constructed PSD correlation matrix; A–B and B–C are high, A–C is low. Ties may change which pair merges.');ck('chain PSD',np.min(np.linalg.eigvalsh(chain))>0)
rr=[]; ss=[]
for ee,vv in [(ei,vi),(em,vm)]:
 q=(vv[:,:2]**2*ee[:2]).sum(1);crit0=abs(vv[:,:2]*np.sqrt(ee[:2])).max(1);pp=np.clip((crit0-.5)/.2,0,1);rr.append(rankdata((rk(q)+rk(pp))/2));ss.append(crit0>.6)
Mrank=np.column_stack(rr);S=np.column_stack(ss);mdtable('consensus',pd.DataFrame({'trait':n2,'individual rank':Mrank[:,0],'means rank':Mrank[:,1],'mean rank':Mrank.mean(1),'selected fraction at .60':S.mean(1)}));heat(Mrank,['Individual','Means'],n2,'Within-fit consensus rank',1,4,'viridis_r');save(22,4,'G02: cross-level descriptive consensus','Equal weight per fit, identical variables, two selected axes. No alignment or probabilistic interpretation.');
loo=[]
for i in range(len(X8)):
 _,ee,vv,_=fit(np.delete(X8,i,axis=0));ww=(vv[:,:2]**2*ee[:2]).sum(1);pp=np.clip((abs(vv[:,:2]*np.sqrt(ee[:2])).max(1)-.5)/.2,0,1);loo.append(rankdata((rk(ww)+rk(pp))/2))
loo=np.array(loo);plt.figure(figsize=(7.5,4.4));plt.boxplot(loo,labels=n8);plt.xticks(rotation=25,ha='right');plt.gca().invert_yaxis();plt.ylabel('Consensus rank');save(22,5,'G08: leave-one-row rank sensitivity','80 deterministic omission refits; not bootstrap intervals and no observations permanently deleted.');metric(22,'G08_rank_spearman_weighted_vs_mean',spearmanr(cr8,rk(m8)).statistic,'rank association');metric(22,'G02_consensus_selected_both_060',sum(S.all(1)),'number of variables selected in both levels');ck('rank weighted equals communality UV',np.allclose(cr8,rk((r8**2).sum(1))));ck('consensus fractions bounded',np.all((S.mean(1)>=0)&(S.mean(1)<=1)));ck('loo dimensions',loo.shape==(80,5))
for name,rows in [('numeric_reference.csv',refs),('figure_inventory.csv',figs)]:
 with (O/name).open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
(O/'tables.json').write_text(json.dumps(tables,indent=2));(O/'numeric_checks.json').write_text(json.dumps(checks,indent=2));print('Figures',len(figs),'metrics',len(refs),'checks',len(checks))
